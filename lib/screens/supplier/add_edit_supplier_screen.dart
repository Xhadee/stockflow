import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/supplier_provider.dart';
import '../../utils/app_colors.dart';

class AddEditSupplierScreen extends ConsumerStatefulWidget {
  final String? supplierId;
  const AddEditSupplierScreen({super.key, this.supplierId});

  @override
  ConsumerState<AddEditSupplierScreen> createState() => _AddEditSupplierScreenState();
}

class _AddEditSupplierScreenState extends ConsumerState<AddEditSupplierScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.supplierId != null) {
      _loadSupplierData();
    }
  }

  Future<void> _loadSupplierData() async {
    // Logique pour charger les données du fournisseur à modifier
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // AppBar personnalisée plus compacte
          SliverAppBar(
            expandedHeight: 100, // ✅ Réduit de 120 à 100
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => context.pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 12), // ✅ Padding réduit
              title: Text(
                widget.supplierId == null ? 'Nouveau fournisseur' : 'Modifier fournisseur',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22, // ✅ Taille réduite de 24 à 22
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),

          // Contenu du formulaire avec padding réduit
          SliverPadding(
            padding: const EdgeInsets.all(16), // ✅ Réduit de 20 à 16
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Avatar preview plus petit
                Center(
                  child: Container(
                    width: 80, // ✅ Réduit de 100 à 80
                    height: 80, // ✅ Réduit de 100 à 80
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.7),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 15, // ✅ Réduit de 20 à 15
                          offset: const Offset(0, 5), // ✅ Réduit de 10 à 5
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _nameController.text.isNotEmpty
                            ? _nameController.text[0].toUpperCase()
                            : 'N',
                        style: const TextStyle(
                          fontSize: 32, // ✅ Réduit de 40 à 32
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20), // ✅ Réduit de 30 à 20

                // Formulaire avec espaces réduits
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Champ Nom
                      _buildField(
                        label: "Nom du fournisseur",
                        controller: _nameController,
                        icon: Icons.business_center_outlined,
                        required: true,
                        onChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 12), // ✅ Réduit de 20 à 12

                      // Champ Téléphone
                      _buildField(
                        label: "Téléphone",
                        controller: _phoneController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12), // ✅ Réduit de 20 à 12

                      // Champ Email
                      _buildField(
                        label: "Email",
                        controller: _emailController,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12), // ✅ Réduit de 20 à 12

                      // Champ Adresse (plus compact)
                      _buildField(
                        label: "Adresse",
                        controller: _addressController,
                        icon: Icons.location_on_outlined,
                        maxLines: 1, // ✅ Réduit de 2 à 1 ligne
                      ),
                      const SizedBox(height: 20), // ✅ Réduit de 30 à 20

                      // Bouton Enregistrer
                      SizedBox(
                        width: double.infinity,
                        height: 52, // ✅ Réduit de 56 à 52
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade200,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14), // ✅ Réduit de 16 à 14
                            ),
                            elevation: 0,
                          ),
                          child: _isSaving
                              ? const SizedBox(
                            height: 22, // ✅ Réduit de 24 à 22
                            width: 22, // ✅ Réduit de 24 à 22
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2, // ✅ Réduit de 2.5 à 2.2
                              color: Colors.white,
                            ),
                          )
                              : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, size: 18), // ✅ Réduit de 20 à 18
                              const SizedBox(width: 6), // ✅ Réduit de 8 à 6
                              Text(
                                widget.supplierId == null
                                    ? 'ENREGISTRER'
                                    : 'METTRE À JOUR',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14, // ✅ Réduit de 15 à 14
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    VoidCallback? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14), // ✅ Réduit de 16 à 14
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8, // ✅ Réduit de 10 à 8
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: (val) {
          if (onChanged != null) onChanged();
        },
        validator: required
            ? (value) {
          if (value == null || value.isEmpty) {
            return 'Ce champ est requis';
          }
          return null;
        }
            : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: AppColors.textGrey,
            fontSize: 13, // ✅ Réduit de 14 à 13
          ),
          prefixIcon: Icon(
            icon,
            color: AppColors.primary,
            size: 18, // ✅ Réduit de 20 à 18
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), // ✅ Réduit de 16 à 14
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14, // ✅ Réduit de 16 à 14
            vertical: 14, // ✅ Réduit de 16 à 14
          ),
          errorStyle: const TextStyle(
            color: Colors.red,
            fontSize: 11, // ✅ Réduit de 12 à 11
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final data = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      };

      final success = widget.supplierId == null
          ? await ref.read(supplierProvider.notifier).addSupplier(data)
          : await ref.read(supplierProvider.notifier).updateSupplier(int.parse(widget.supplierId!), data);

      if (mounted && success) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 18, // ✅ Réduit de 20 à 18
                ),
                const SizedBox(width: 10), // ✅ Réduit de 12 à 10
                Text(
                  widget.supplierId == null
                      ? 'Fournisseur ajouté'
                      : 'Fournisseur mis à jour',
                  style: const TextStyle(fontSize: 14), // ✅ Ajout d'une taille de police
                ),
              ],
            ),
            backgroundColor: AppColors.kpiGreenIcon,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // ✅ Réduit de 10 à 8
            ),
            margin: const EdgeInsets.all(16), // ✅ Réduit de 20 à 16
            duration: const Duration(seconds: 2), // ✅ Plus court
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}