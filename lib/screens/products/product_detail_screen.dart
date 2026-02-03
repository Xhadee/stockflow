import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _product;

  @override
  void initState() {
    super.initState();
    _fetchProduct();
  }

  Future<void> _fetchProduct() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final url = Uri.parse(
        'http://10.0.2.2/stockflow/product_detail.php?id=${widget.productId}',
      );

      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['ok'] == true) {
        setState(() {
          _product = data['product'];
        });
      } else {
        setState(() {
          _error = data['message'] ?? 'Produit introuvable';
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

  // ================= LOGIQUE D'ÉDITION ET SUPPRESSION =================

  Future<void> _deleteProduct() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text("Confirmer la suppression"),
            content: const Text(
                "Êtes-vous sûr de vouloir supprimer ce produit ? Cette action est irréversible."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text("Annuler"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(
                  "Supprimer",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      try {
        final url = Uri.parse(
          'http://10.0.2.2/stockflow/delete_product.php?id=${widget.productId}',
        );

        final response = await http.delete(url);
        final data = jsonDecode(response.body);

        if (data['ok'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Produit supprimé avec succès"),
                backgroundColor: Colors.green,
              ),
            );
            context.pop(true); // Retour avec succès
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    data['message'] ?? 'Erreur lors de la suppression'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur de connexion"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _editProduct() async {
    final result = await context.push(
      '/edit-product/${widget.productId}',
    );

    if (result == true) {
      await _fetchProduct();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Produit mis à jour avec succès"),
            backgroundColor: Color(0xFF6FCF97),
          ),
        );
      }
    }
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
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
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
            onTap: () => context.go('/products'),
            // ✅ CORRECTION ICI : Aller directement à la liste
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
          Expanded(
            child: Text(
              "Détails du produit",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1D1F),
                letterSpacing: -0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (_product != null) ..._buildAppBarActions(),
        ],
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      // Icône Édition
      Container(
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF2A85FF).withOpacity(0.1),
        ),
        child: IconButton(
          onPressed: _editProduct,
          icon: const Icon(
            Icons.edit_rounded,
            size: 20,
            color: Color(0xFF2A85FF),
          ),
        ),
      ),

      // Icône Suppression (rouge)
      Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFEB5757).withOpacity(0.1),
        ),
        child: IconButton(
          onPressed: _deleteProduct,
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 20,
            color: Color(0xFFEB5757),
          ),
        ),
      ),
    ];
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    return RefreshIndicator.adaptive(
      onRefresh: _fetchProduct,
      color: const Color(0xFF2A85FF),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(),
            _buildProductDetails(),
            _buildActionButtons(),
            _buildProductInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          height: 24,
          width: 200,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 20,
          width: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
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
              onPressed: _fetchProduct,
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

  Widget _buildProductImage() {
    final product = _product!;
    final String? imageUrl = product['image_url'];

    return Container(
      height: 280,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
                color: const Color(0xFF2A85FF),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFFF4F4F4),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Color(0xFF9A9FA5),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Image non disponible",
                    style: TextStyle(
                      color: Color(0xFF6F767E),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          },
        )
            : Container(
          color: const Color(0xFFF4F4F4),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Color(0xFF9A9FA5),
              ),
              SizedBox(height: 12),
              Text(
                "Aucune image",
                style: TextStyle(
                  color: Color(0xFF6F767E),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductDetails() {
    final product = _product!;
    final int stock = product['quantity'] ?? 0;
    final bool lowStock = stock <= 5 && stock > 0;
    final bool outOfStock = stock == 0;
    final double price = double.tryParse(product['price']?.toString() ?? '0') ??
        0.0;
    final String category = product['category_name'] ?? "—";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nom du produit
          Text(
            product['name'],
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1D1F),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),

          // Catégorie
          Row(
            children: [
              Icon(
                Icons.category_outlined,
                size: 16,
                color: const Color(0xFF6F767E).withOpacity(0.7),
              ),
              const SizedBox(width: 6),
              Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF6F767E),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Prix et stock
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Prix
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Prix",
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF6F767E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${price.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2A85FF),
                    ),
                  ),
                ],
              ),

              // Stock
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Stock disponible",
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF6F767E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: outOfStock
                          ? const Color(0xFFEB5757).withOpacity(0.1)
                          : lowStock
                          ? const Color(0xFFF2994A).withOpacity(0.1)
                          : const Color(0xFF6FCF97).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: outOfStock
                            ? const Color(0xFFEB5757).withOpacity(0.3)
                            : lowStock
                            ? const Color(0xFFF2994A).withOpacity(0.3)
                            : const Color(0xFF6FCF97).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          outOfStock
                              ? Icons.cancel_outlined
                              : lowStock
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_outline,
                          size: 16,
                          color: outOfStock
                              ? const Color(0xFFEB5757)
                              : lowStock
                              ? const Color(0xFFF2994A)
                              : const Color(0xFF6FCF97),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$stock unités",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: outOfStock
                                ? const Color(0xFFEB5757)
                                : lowStock
                                ? const Color(0xFFF2994A)
                                : const Color(0xFF6FCF97),
                          ),
                        ),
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

  Widget _buildActionButtons() {
    final product = _product!;
    final int stock = product['quantity'] ?? 0;
    final bool outOfStock = stock == 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          // Bouton mouvements de stock
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF2A85FF), Color(0xFF1C6EE6)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2A85FF).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () {
                  context.push(
                    '/stock-movements',
                    extra: {
                      'productId': widget.productId,
                      'productName': product['name'],
                    },
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.swap_vert_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "Voir les mouvements de stock",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),


        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    final product = _product!;
    final String? sku = product['sku'];
    final String? createdAt = product['created_at'];
    final String? description = product['description'];

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SKU
          if (sku != null && sku.isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.qr_code_rounded,
              label: "SKU",
              value: sku,
            ),
            const SizedBox(height: 16),
          ],

          // Date de création
          if (createdAt != null && createdAt.isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.calendar_today_rounded,
              label: "Date d'ajout",
              value: createdAt,
            ),
            const SizedBox(height: 16),
          ],

          // Description
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 20,
                    color: const Color(0xFF6F767E).withOpacity(0.7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF6F767E),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  (description
                      ?.trim()
                      .isNotEmpty ?? false)
                      ? description!
                      : "Aucune description fournie pour ce produit.",
                  style: TextStyle(
                    fontSize: 15,
                    color: const Color(0xFF1A1D1F),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color(0xFF6F767E).withOpacity(0.7),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: const Color(0xFF6F767E),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1D1F),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  }