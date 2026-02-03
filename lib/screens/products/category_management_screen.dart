import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;

  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _minStockController;
  late TextEditingController _initialStockController;
  late TextEditingController _descriptionController;
  late TextEditingController _skuController;

  File? _imageFile;
  bool _isLoading = false;
  bool _isLoadingData = false;
  String? _selectedCategory;
  final List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _priceController = TextEditingController();
    _minStockController = TextEditingController();
    _initialStockController = TextEditingController();
    _descriptionController = TextEditingController();
    _skuController = TextEditingController();

    if (widget.productId != null) {
      _loadProductData();
    }
    _fetchCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _minStockController.dispose();
    _initialStockController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/categories.php');
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['ok'] == true) {
        setState(() {
          _categories.clear();
          _categories.addAll(List<String>.from(data['categories']));
        });
      }
    } catch (e) {
      // Gérer l'erreur silencieusement
    }
  }

  Future<void> _loadProductData() async {
    setState(() => _isLoadingData = true);

    try {
      final url = Uri.parse(
        'http://10.0.2.2/stockflow/product_detail.php?id=${widget.productId}',
      );
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['ok'] == true) {
        final product = data['product'];
        _nameController.text = product['name'] ?? '';
        _priceController.text = product['price']?.toString() ?? '';
        _minStockController.text = product['min_stock']?.toString() ?? '5';
        _initialStockController.text = product['quantity']?.toString() ?? '0';
        _descriptionController.text = product['description'] ?? '';
        _skuController.text = product['sku'] ?? '';
        _selectedCategory = product['category_name'];
      }
    } catch (e) {
      // Gérer l'erreur
    } finally {
      setState(() => _isLoadingData = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productId != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(isEditing),
            Expanded(
              child: _buildContent(isEditing),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(bool isEditing) {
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
          Expanded(
            child: Text(
              isEditing ? "Modifier le produit" : "Nouveau produit",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D1F),
              ),
            ),
          ),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2A85FF), Color(0xFF1C6EE6)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _isLoading ? null : _saveProduct,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text(
                "Enregistrer",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(bool isEditing) {
    if (_isLoadingData && isEditing) {
      return _buildLoadingState();
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSection(),
            const SizedBox(height: 32),
            _buildFormSection(isEditing),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: const Color(0xFF2A85FF),
            strokeWidth: 2,
          ),
          const SizedBox(height: 16),
          const Text(
            "Chargement des données...",
            style: TextStyle(
              color: Color(0xFF6F767E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFF8FAFD),
                const Color(0xFFF8FAFD).withOpacity(0.8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: _imageFile != null
                ? Image.file(_imageFile!, fit: BoxFit.cover)
                : widget.productId != null && !_isLoadingData
                ? FutureBuilder(
              future: _getProductImage(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return Image.network(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderIcon();
                    },
                  );
                }
                return _buildPlaceholderIcon();
              },
            )
                : _buildPlaceholderIcon(),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _pickImage,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(color: const Color(0xFF2A85FF).withOpacity(0.3)),
          ),
          icon: const Icon(
            Icons.camera_alt_rounded,
            size: 18,
            color: Color(0xFF2A85FF),
          ),
          label: const Text(
            "Changer l'image",
            style: TextStyle(
              color: Color(0xFF2A85FF),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: Color(0xFF9A9FA5),
          ),
          SizedBox(height: 8),
          Text(
            "Ajouter une image",
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6F767E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection(bool isEditing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre section
        Container(
          padding: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: const Color(0xFFF4F4F4),
                width: 2,
              ),
            ),
          ),
          child: const Text(
            "INFORMATIONS DU PRODUIT",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2A85FF),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Nom du produit
        _buildFormField(
          label: "Nom du produit *",
          hintText: "Ex: Clavier Mécanique RGB",
          icon: Icons.shopping_bag_outlined,
          controller: _nameController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le nom est obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Catégorie (si disponible)
        if (_categories.isNotEmpty) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Catégorie",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF4F4F4),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    hint: const Text(
                      "Sélectionnez une catégorie",
                      style: TextStyle(color: Color(0xFF6F767E)),
                    ),
                    items: _categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(
                          category,
                          style: const TextStyle(
                            color: Color(0xFF1A1D1F),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        // Prix
        _buildFormField(
          label: "Prix de vente (FCFA) *",
          hintText: "Ex: 45000",
          icon: Icons.payments_outlined,
          controller: _priceController,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le prix est obligatoire';
            }
            if (double.tryParse(value) == null) {
              return 'Prix invalide';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // SKU
        _buildFormField(
          label: "Référence (SKU)",
          hintText: "Ex: PROD-001",
          icon: Icons.qr_code_rounded,
          controller: _skuController,
        ),
        const SizedBox(height: 20),

        // Description
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Description",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1D1F),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.transparent),
              ),
              child: TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Décrivez votre produit...",
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                  hintStyle: const TextStyle(color: Color(0xFF9A9FA5)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),

        // Section stock
        Container(
          padding: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: const Color(0xFFF4F4F4),
                width: 2,
              ),
            ),
          ),
          child: const Text(
            "GESTION DU STOCK",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2A85FF),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 24),

        Row(
          children: [
            // Seuil d'alerte
            Expanded(
              child: _buildFormField(
                label: "Seuil d'alerte",
                hintText: "Ex: 5",
                icon: Icons.warning_amber_rounded,
                controller: _minStockController,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),

            // Stock initial (uniquement pour création)
            if (!isEditing)
              Expanded(
                child: _buildFormField(
                  label: "Stock initial *",
                  hintText: "Ex: 20",
                  icon: Icons.inventory_2_outlined,
                  controller: _initialStockController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Stock initial requis';
                    }
                    final stock = int.tryParse(value);
                    if (stock == null || stock < 0) {
                      return 'Stock invalide';
                    }
                    return null;
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 40),

        // Bouton enregistrer en bas
        SizedBox(
          width: double.infinity,
          child: _buildBottomSaveButton(),
        ),
      ],
    );
  }

  Widget _buildFormField({
    required String label,
    required String hintText,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1D1F),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.transparent),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: Color(0xFF9A9FA5)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              prefixIcon: Icon(
                icon,
                size: 20,
                color: const Color(0xFF6F767E),
              ),
            ),
            style: const TextStyle(
              color: Color(0xFF1A1D1F),
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSaveButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2A85FF), Color(0xFF1C6EE6)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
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
          onTap: _isLoading ? null : _saveProduct,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _isLoading
                  ? [
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
                const SizedBox(width: 12),
                const Text(
                  "Enregistrement...",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ]
                  : [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 12),
                const Text(
                  "Enregistrer le produit",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= LOGIQUE MÉTIER =================
  Future<String?> _getProductImage() async {
    if (widget.productId == null) return null;

    try {
      final url = Uri.parse(
        'http://10.0.2.2/stockflow/product_detail.php?id=${widget.productId}',
      );
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['ok'] == true) {
        return data['product']['image_url'];
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Impossible de sélectionner l'image"),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse(widget.productId != null
          ? 'http://10.0.2.2/stockflow/product_update.php'
          : 'http://10.0.2.2/stockflow/product_create.php');

      var request = http.MultipartRequest('POST', url);

      // Données de base
      request.fields['name'] = _nameController.text.trim();
      request.fields['price'] = _priceController.text.trim();
      request.fields['description'] = _descriptionController.text.trim();
      request.fields['sku'] = _skuController.text.trim().isNotEmpty
          ? _skuController.text.trim()
          : DateTime.now().millisecondsSinceEpoch.toString();

      if (_selectedCategory != null) {
        request.fields['category_name'] = _selectedCategory!;
      }

      // Gestion du stock
      if (widget.productId != null) {
        request.fields['product_id'] = widget.productId!;
        request.fields['min_stock'] = _minStockController.text.trim().isNotEmpty
            ? _minStockController.text.trim()
            : '5';
      } else {
        request.fields['quantity'] = _initialStockController.text.trim();
        request.fields['min_stock'] = _minStockController.text.trim().isNotEmpty
            ? _minStockController.text.trim()
            : '5';
      }

      // Image
      if (_imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', _imageFile!.path),
        );
      }

      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      if (data['ok'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.productId != null
                  ? "Produit modifié avec succès"
                  : "Produit ajouté avec succès",
            ),
            backgroundColor: const Color(0xFF6FCF97),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        // Retourner à la page précédente avec succès
        if (mounted) {
          context.pop(true);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Erreur lors de l\'enregistrement'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Erreur de connexion au serveur"),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}