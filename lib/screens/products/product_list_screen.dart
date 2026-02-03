// screens/product/product_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/product_provider.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      body: SafeArea(
        child: productState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Erreur: $err')),
          data: (products) {
            // Filtrage logique
            final filtered = products.where((p) {
              final matchesSearch = p['name'].toString().toLowerCase().contains(_searchController.text.toLowerCase());
              final matchesCat = _selectedCategory == null || p['category_name'] == _selectedCategory;
              return matchesSearch && matchesCat;
            }).toList();

            return CustomScrollView(
              slivers: [
                // En-tête qui peut disparaître ou rester (SliverAppBar)
                SliverToBoxAdapter(child: _buildHeader(products.length)),

                // Filtres de catégories
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _CategoryHeaderDelegate(
                    categories: _extractCategories(products),
                    selectedCategory: _selectedCategory,
                    onSelect: (cat) => setState(() => _selectedCategory = cat),
                  ),
                ),

                // Grille de produits
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) => _ProductCard(product: filtered[index]),
                      childCount: filtered.length,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  // --- Logique d'extraction des catégories ---
  List<Map<String, dynamic>> _extractCategories(List<dynamic> products) {
    final cats = products.map((p) => p['category_name'].toString()).toSet().toList();
    return cats.map((name) => {'name': name, 'count': products.where((p) => p['category_name'] == name).length}).toList();
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Nos Produits", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text("$count articles en stock", style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          _buildSearchField(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: "Rechercher...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => context.push('/add-product'),
      backgroundColor: const Color(0xFF2A85FF),
      label: const Text("Ajouter"),
      icon: const Icon(Icons.add),
    );
  }
}

// --- Delegate pour garder les catégories épinglées en haut au scroll ---
class _CategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  final List<Map<String, dynamic>> categories;
  final String? selectedCategory;
  final Function(String?) onSelect;

  _CategoryHeaderDelegate({required this.categories, required this.selectedCategory, required this.onSelect});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFFF8FAFD),
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _chip("Tous", selectedCategory == null, () => onSelect(null));
          final cat = categories[index - 1];
          return _chip(cat['name'], selectedCategory == cat['name'], () => onSelect(cat['name']));
        },
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFF2A85FF),
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
      ),
    );
  }

  @override double get maxExtent => 60;
  @override double get minExtent => 60;
  @override bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}

class _ProductCard extends StatelessWidget {
  final dynamic product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary( // Optimisation GPU
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Expanded(child: Container(color: Colors.grey[200], child: const Icon(Icons.image, size: 50))),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("${product['price']} FCFA", style: const TextStyle(color: Color(0xFF2A85FF))),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}