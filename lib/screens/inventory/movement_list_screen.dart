import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class MovementListScreen extends ConsumerStatefulWidget {
  const MovementListScreen({super.key});

  @override
  ConsumerState<MovementListScreen> createState() => _MovementListScreenState();
}

class _MovementListScreenState extends ConsumerState<MovementListScreen> {
  String _selectedFilter = 'all'; // all, in, out
  List<dynamic> _movements = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/stock_movements_list.php');
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['ok'] == true) {
        setState(() {
          _movements = List.from(data['movements']);
        });
      } else {
        setState(() {
          _error = data['message'] ?? 'Erreur lors du chargement';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur de connexion au serveur';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredMovements {
    if (_selectedFilter == 'all') return _movements;
    return _movements.where((movement) {
      return movement['type'] == _selectedFilter;
    }).toList();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildStatsHeader(),
            _buildFilterBar(),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: Color(0xFF1A1D1F),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Historique des mouvements",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D1F),
              ),
            ),
          ),
          IconButton(
            onPressed: _loadMovements,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: Color(0xFF2A85FF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    final totalIn = _movements
        .where((m) => m['type'] == 'in')
        .fold<int>(0, (sum, m) => sum + (m['quantity'] as int));

    final totalOut = _movements
        .where((m) => m['type'] == 'out')
        .fold<int>(0, (sum, m) => sum + (m['quantity'] as int));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFD),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard(
            label: "Total Entrées",
            value: "+$totalIn",
            icon: Icons.south_west_rounded,
            color: const Color(0xFF6FCF97),
          ),
          _buildStatCard(
            label: "Total Sorties",
            value: "-$totalOut",
            icon: Icons.north_east_rounded,
            color: const Color(0xFFEB5757),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6F767E),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFF4F4F4),
            width: 2,
          ),
        ),
      ),
      child: Row(
        children: [
          _buildFilterButton(
            label: "Tous",
            value: 'all',
            isSelected: _selectedFilter == 'all',
          ),
          const SizedBox(width: 12),
          _buildFilterButton(
            label: "Entrées",
            value: 'in',
            isSelected: _selectedFilter == 'in',
          ),
          const SizedBox(width: 12),
          _buildFilterButton(
            label: "Sorties",
            value: 'out',
            isSelected: _selectedFilter == 'out',
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required String label,
    required String value,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2A85FF) : const Color(0xFFF4F4F4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF6F767E),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    if (_filteredMovements.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator.adaptive(
      onRefresh: _loadMovements,
      color: const Color(0xFF2A85FF),
      backgroundColor: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _filteredMovements.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return _buildMovementCard(_filteredMovements[index]);
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 40,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF4F4F4),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Color(0xFFEB5757),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF1A1D1F),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadMovements,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2A85FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text("Réessayer"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF4F4F4),
              ),
              child: const Icon(
                Icons.swap_vert_rounded,
                size: 48,
                color: Color(0xFF9A9FA5),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Aucun mouvement",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1D1F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Aucun mouvement de stock n'a été enregistré pour le moment",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6F767E),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovementCard(Map<String, dynamic> movement) {
    final bool isEntry = movement['type'] == 'in';
    final int quantity = movement['quantity'] ?? 0;
    final String productName = movement['product_name'] ?? 'Produit inconnu';
    final String? notes = movement['notes'];
    final DateTime? date = movement['created_at'] != null
        ? DateTime.parse(movement['created_at'])
        : null;
    final String? user = movement['user_name'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Row(
            children: [
              // Icône de type
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isEntry
                      ? const Color(0xFF6FCF97).withOpacity(0.1)
                      : const Color(0xFFEB5757).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isEntry ? Icons.south_west_rounded : Icons.north_east_rounded,
                  size: 18,
                  color: isEntry ? const Color(0xFF6FCF97) : const Color(0xFFEB5757),
                ),
              ),
              const SizedBox(width: 12),

              // Type et date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEntry ? "ENTRÉE DE STOCK" : "SORTIE DE STOCK",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isEntry
                            ? const Color(0xFF6FCF97)
                            : const Color(0xFFEB5757),
                        letterSpacing: 1.2,
                      ),
                    ),
                    if (date != null)
                      Text(
                        DateFormat('dd MMM yyyy à HH:mm').format(date),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6F767E),
                        ),
                      ),
                  ],
                ),
              ),

              // Quantité
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isEntry
                      ? const Color(0xFF6FCF97).withOpacity(0.1)
                      : const Color(0xFFEB5757).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${isEntry ? '+' : '-'}$quantity",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isEntry ? const Color(0xFF6FCF97) : const Color(0xFFEB5757),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Produit
          Text(
            productName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1D1F),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 8),

          // Notes (si présentes)
          if (notes != null && notes.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    notes,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6F767E),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),

          // Utilisateur
          if (user != null)
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: const Color(0xFF6F767E).withOpacity(0.7),
                ),
                const SizedBox(width: 6),
                Text(
                  "Par $user",
                  style: TextStyle(
                    fontSize: 12,
                    color: const Color(0xFF6F767E).withOpacity(0.8),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () {
        context.push('/add-movement');
      },
      backgroundColor: const Color(0xFF2A85FF),
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.add, size: 20),
      ),
      label: const Text(
        "Nouveau mouvement",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}