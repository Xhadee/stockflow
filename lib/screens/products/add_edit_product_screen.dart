import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../utils/app_colors.dart';
import '../../providers/supplier_provider.dart'; // Import Fournisseurs
import '../../providers/category_provider.dart'; // Import Catégories
import '../../providers/product_provider.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;

  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _minStockController;
  late TextEditingController _initialStockController;
  late TextEditingController _skuController;
  late TextEditingController _descriptionController;

  // Variables pour les IDs de relations
  String? _selectedSupplierId;
  String? _selectedCategoryId;

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _priceController = TextEditingController();
    _minStockController = TextEditingController();
    _initialStockController = TextEditingController();
    _skuController = TextEditingController();
    _descriptionController = TextEditingController();

    if (widget.productId != null) {
      _loadProductData();
    }
  }

  Future<void> _loadProductData() async {
    // Ici, on récupère les données du produit via le provider pour pré-remplir les champs
    final products = ref.read(productProvider).value;
    if (products != null) {
      final p = products.firstWhere((element) => element.id.toString() == widget.productId);
      _nameController.text = p.name;
      _priceController.text = p.price.toString();
      _initialStockController.text = p.quantity.toString();
      _skuController.text = p.sku;
      _descriptionController.text = p.description ?? '';
      _selectedCategoryId = p.categoryId?.toString();
      _selectedSupplierId = p.supplierId?.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _minStockController.dispose();
    _initialStockController.dispose();
    _skuController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productId != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(isEditing),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildImagePicker(),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildSectionHeader('INFORMATIONS GÉNÉRALES', Icons.info_outline_rounded),
                      const SizedBox(height: 16),
                      _buildField(
                        label: "Nom du produit",
                        controller: _nameController,
                        icon: Icons.shopping_bag_outlined,
                        hint: "Ex: Clavier Mécanique",
                        validator: (v) => v!.isEmpty ? "Nom requis" : null,
                      ),
                      const SizedBox(height: 16),
                      _buildField(
                        label: "SKU / Code produit",
                        controller: _skuController,
                        icon: Icons.qr_code_rounded,
                        hint: "Ex: KB-RGB-001",
                      ),
                      const SizedBox(height: 16),
                      _buildField(
                        label: "Prix de vente (FCFA)",
                        controller: _priceController,
                        icon: Icons.payments_outlined,
                        hint: "Ex: 45000",
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? "Prix requis" : null,
                      ),
                      const SizedBox(height: 24),

                      _buildSectionHeader('RELATIONS (FOURNISSEUR & CATÉGORIE)', Icons.rebase_edit),
                      const SizedBox(height: 16),
                      _buildSupplierDropdown(),
                      const SizedBox(height: 16),
                      _buildCategoryDropdown(),
                      const SizedBox(height: 24),

                      _buildSectionHeader('GESTION DES STOCKS', Icons.inventory_2_outlined),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildField(
                              label: "Stock initial",
                              controller: _initialStockController,
                              icon: Icons.inventory_2_outlined,
                              hint: "Ex: 20",
                              keyboardType: TextInputType.number,
                              enabled: !isEditing, // On ne change pas le stock initial en édition
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildField(
                              label: "Seuil d'alerte",
                              controller: _minStockController,
                              icon: Icons.warning_amber_rounded,
                              hint: "Ex: 5",
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _buildSectionHeader('DESCRIPTION', Icons.description_outlined),
                      const SizedBox(height: 16),
                      _buildField(
                        label: "Description",
                        controller: _descriptionController,
                        icon: Icons.notes_rounded,
                        hint: "Détails du produit...",
                        maxLines: 3,
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS DE DROPDOWN ---

  Widget _buildSupplierDropdown() {
    final suppliersAsync = ref.watch(supplierProvider);
    return suppliersAsync.when(
      data: (list) => _buildDropdownField(
        label: "Fournisseur",
        value: _selectedSupplierId,
        icon: Icons.business_rounded,
        items: list.map((s) => DropdownMenuItem(value: s.id.toString(), child: Text(s.name))).toList(),
        onChanged: (val) => setState(() => _selectedSupplierId = val),
      ),
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const Text("Erreur de chargement des fournisseurs"),
    );
  }

  Widget _buildCategoryDropdown() {
    final categoriesAsync = ref.watch(categoryProvider);
    return categoriesAsync.when(
      data: (list) => _buildDropdownField(
        label: "Catégorie",
        value: _selectedCategoryId,
        icon: Icons.category_rounded,
        items: list.map((c) => DropdownMenuItem(value: c.id.toString(), child: Text(c.name))).toList(),
        onChanged: (val) => setState(() => _selectedCategoryId = val),
      ),
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const Text("Erreur de chargement des catégories"),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  // --- LOGIQUE DE SAUVEGARDE ---

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      // Si widget.productId != null, on appelle product_update.php, sinon product_create.php
      final isEditing = widget.productId != null;
      var uri = Uri.parse(isEditing
          ? 'http://10.0.2.2/stockflow/product_update.php'
          : 'http://10.0.2.2/stockflow/product_create.php');

      var request = http.MultipartRequest('POST', uri);

      if (isEditing) request.fields['id'] = widget.productId!;

      request.fields['name'] = _nameController.text.trim();
      request.fields['price'] = _priceController.text.trim();
      request.fields['quantity'] = _initialStockController.text.trim();
      request.fields['sku'] = _skuController.text.trim();
      request.fields['description'] = _descriptionController.text.trim();
      request.fields['supplier_id'] = _selectedSupplierId ?? '';
      request.fields['category_id'] = _selectedCategoryId ?? '';

      if (_imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _imageFile!.path));
      }

      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      if (data['ok'] == true) {
        ref.read(productProvider.notifier).refresh(); // Rafraîchir la liste
        if (mounted) context.pop(true);
      } else {
        throw data['message'] ?? 'Erreur lors de l\'enregistrement';
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- UI COMPONENTS (ABRÉGÉS POUR LE CODE COMPLET) ---

  SliverAppBar _buildAppBar(bool isEditing) {
    return SliverAppBar(
      expandedHeight: 100, pinned: true, backgroundColor: Colors.white, elevation: 0,
      leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
      flexibleSpace: FlexibleSpaceBar(title: Text(isEditing ? "Modifier" : "Nouveau")),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextButton(
            onPressed: _isLoading ? null : _saveProduct,
            style: TextButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("ENREGISTRER"),
          ),
        )
      ],
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: GestureDetector(
        onTap: _pickImage,
        child: Container(
          width: 120, height: 120,
          decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
          child: _imageFile != null
              ? ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.file(_imageFile!, fit: BoxFit.cover))
              : const Icon(Icons.add_a_photo_rounded, size: 40, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(children: [
      Icon(icon, size: 18, color: AppColors.primary),
      const SizedBox(width: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
    ]);
  }

  Widget _buildField({required String label, required TextEditingController controller, required IconData icon, required String hint, TextInputType keyboardType = TextInputType.text, String? Function(String?)? validator, int maxLines = 1, bool enabled = true}) {
    return TextFormField(
      controller: controller, keyboardType: keyboardType, validator: validator, maxLines: maxLines, enabled: enabled,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)), filled: true, fillColor: Colors.white),
    );
  }
}