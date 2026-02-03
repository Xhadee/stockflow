import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class StockMovementListScreen extends StatefulWidget {
  final String productId;
  final String productName;

  const StockMovementListScreen({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  State<StockMovementListScreen> createState() =>
      _StockMovementListScreenState();
}

class _StockMovementListScreenState extends State<StockMovementListScreen> {
  bool _isLoading = true;
  bool _isRefreshing = false;
  List<dynamic> _movements = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMovements();
  }

  Future<void> _fetchMovements({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else {
      setState(() => _isRefreshing = true);
    }

    try {
      final url = Uri.parse(
        'http://10.0.2.2/stockflow/stock_movements_by_product.php?product_id=${widget.productId}',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data['ok'] == true) {
          setState(() {
            _movements = List<dynamic>.from(data['data']);
            _errorMessage = null;
          });
        } else {
          setState(() => _errorMessage = data['message'] ?? 'Erreur inconnue');
          _showSnackBar('Erreur: ${data['message']}');
        }
      } else {
        setState(() => _errorMessage = 'Erreur HTTP ${response.statusCode}');
        _showSnackBar('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _errorMessage = 'Impossible de charger les mouvements');
      _showSnackBar('Erreur: $e');
    } finally {
      if (showLoading) {
        setState(() => _isLoading = false);
      } else {
        setState(() => _isRefreshing = false);
      }
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isSuccess ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteMovement(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce mouvement ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/stock_movements_delete.php');
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': id}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(utf8.decode(resp.bodyBytes));

      if (data['ok'] == true) {
        _showSnackBar("Mouvement supprimé", isSuccess: true);
        // Mettre à jour la liste localement
        setState(() {
          _movements.removeWhere((m) => m['id'] == id);
        });
        // Rafraîchir depuis le serveur
        await _fetchMovements(showLoading: false);
      } else {
        _showSnackBar("Erreur: ${data['message']}");
      }
    } catch (e) {
      _showSnackBar("Erreur serveur: $e");
    }
  }

  Future<void> _editMovement(Map movement) async {
    final typeController = TextEditingController(text: movement['type']);
    final quantityController = TextEditingController(text: movement['quantity'].toString());
    final reasonController = TextEditingController(text: movement['reason'] ?? '');

    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Modifier le mouvement"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: typeController.text,
                    items: const [
                      DropdownMenuItem(value: 'in', child: Text('Entrée')),
                      DropdownMenuItem(value: 'out', child: Text('Sortie')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        typeController.text = v;
                        setState(() {}); // Refresh the dialog
                      }
                    },
                    decoration: const InputDecoration(labelText: 'Type'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantité'),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Quantité requise';
                      final qty = int.tryParse(value);
                      if (qty == null || qty <= 0) return 'Quantité invalide';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: reasonController,
                    decoration: const InputDecoration(labelText: 'Raison'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () {
                  final qty = int.tryParse(quantityController.text);
                  if (qty == null || qty <= 0) {
                    _showSnackBar("Quantité invalide");
                    return;
                  }
                  Navigator.pop(context, true);
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );

    if (updated != true) return;

    final qty = int.tryParse(quantityController.text) ?? 0;
    if (qty <= 0) {
      _showSnackBar("Quantité invalide");
      return;
    }

    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/stock_movements_update.php');
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': movement['id'],
          'type': typeController.text,
          'quantity': qty,
          'reason': reasonController.text,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(utf8.decode(resp.bodyBytes));
      debugPrint("Update response: $data");

      if (data['ok'] == true) {
        _showSnackBar("Mouvement mis à jour", isSuccess: true);
        // Mettre à jour l'élément localement
        final index = _movements.indexWhere((m) => m['id'] == movement['id']);
        if (index != -1) {
          setState(() {
            _movements[index] = {
              ..._movements[index],
              'type': typeController.text,
              'quantity': qty,
              'reason': reasonController.text,
            };
          });
        }
        // Rafraîchir depuis le serveur
        await _fetchMovements(showLoading: false);
      } else {
        _showSnackBar("Erreur: ${data['message']}");
      }
    } catch (e) {
      _showSnackBar("Erreur serveur: $e");
    }
  }

  Widget _buildMovementCard(Map m) {
    final isIn = m['type'] == 'in';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isIn ? Colors.green : Colors.red,
            child: Icon(
              isIn ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isIn ? "Entrée de stock" : "Sortie de stock",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  m['reason']?.isNotEmpty == true ? m['reason']! : '—',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 4),
                Text(
                  m['created_at']?.toString() ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${isIn ? '+' : '-'}${m['quantity']}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isIn ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'edit') _editMovement(m);
                  if (value == 'delete') _deleteMovement(m['id'].toString());
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 8),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Supprimer', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mouvements – ${widget.productName}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading || _isRefreshing
                ? null
                : () => _fetchMovements(showLoading: false),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: () => _fetchMovements(showLoading: false),
        child: _errorMessage != null
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _fetchMovements(),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        )
            : _movements.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text("Aucun mouvement trouvé"),
              const SizedBox(height: 8),
              Text(
                "Produit: ${widget.productName}",
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _movements.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildMovementCard(_movements[index]);
          },
        ),
      ),
    );
  }
}