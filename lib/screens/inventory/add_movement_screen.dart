import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

class AddMovementScreen extends ConsumerStatefulWidget {
  const AddMovementScreen({super.key});

  @override
  ConsumerState<AddMovementScreen> createState() => _AddMovementScreenState();
}

class _AddMovementScreenState extends ConsumerState<AddMovementScreen> {
  final _formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> _products = [];
  String? _selectedProductId;
  String _type = 'in';
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  bool _isLoading = false;
  bool _isFetchingProducts = false;
  String? _fetchError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchProducts();
    });
  }

  Future<void> _fetchProducts() async {
    if (_isFetchingProducts) return;

    setState(() {
      _isFetchingProducts = true;
      _fetchError = null;
    });

    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/products_list.php');
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data['ok'] == true) {
          final products = List<Map<String, dynamic>>.from(data['products']);
          setState(() {
            _products = products;
            if (products.isNotEmpty) {
              _selectedProductId = products[0]['id'];
            }
          });
        } else {
          setState(() {
            _fetchError = data['message'] ?? 'Erreur inconnue';
          });
          _showSnackBar("Erreur: ${data['message']}");
        }
      } else {
        setState(() {
          _fetchError = 'Erreur HTTP ${response.statusCode}';
        });
        _showSnackBar("Erreur serveur: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _fetchError = 'Impossible de charger les produits';
      });
      _showSnackBar("Erreur: ${e.toString()}");
    } finally {
      setState(() {
        _isFetchingProducts = false;
      });
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveMovement() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null) {
      _showSnackBar("Veuillez sélectionner un produit");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/stock_movements_create.php');

      final quantity = int.tryParse(_quantityController.text);
      if (quantity == null || quantity <= 0) {
        _showSnackBar("Quantité invalide");
        return;
      }

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'product_id': _selectedProductId,
          'type': _type,
          'quantity': quantity,
          'reason': _reasonController.text.trim(),
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data['ok'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Mouvement enregistré !"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        _showSnackBar("Erreur: ${data['message']}");
      }
    } on FormatException {
      _showSnackBar("Erreur de format de réponse");
    } catch (e) {
      _showSnackBar("Erreur serveur: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un mouvement de stock"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isFetchingProducts
          ? const Center(child: CircularProgressIndicator())
          : _fetchError != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_fetchError!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchProducts,
              child: const Text("Réessayer"),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Produit
              const Text("Produit",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedProductId,
                items: _products
                    .map((p) => DropdownMenuItem(
                  value: p['id'].toString(),
                  child: Text(p['name'].toString()),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedProductId = v),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez sélectionner un produit';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Type
              const Text("Type",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'in', child: Text("Entrée")),
                  DropdownMenuItem(value: 'out', child: Text("Sortie")),
                ],
                onChanged: (v) => setState(() => _type = v!),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quantité
              const Text("Quantité",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "Quantité requise";
                  }
                  final quantity = int.tryParse(v);
                  if (quantity == null) {
                    return "Veuillez entrer un nombre valide";
                  }
                  if (quantity <= 0) {
                    return "La quantité doit être supérieure à 0";
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: "Ex: 10",
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Raison
              const Text("Raison (optionnel)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "Ex: Réapprovisionnement",
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Bouton
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMovement,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text("Enregistrer",
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}