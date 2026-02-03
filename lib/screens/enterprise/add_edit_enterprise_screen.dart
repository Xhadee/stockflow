import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/enterprise_provider.dart';
import '../../models/enterprise_model.dart';

class AddEditEnterpriseScreen extends ConsumerStatefulWidget {
  final String? enterpriseId; // Si null => Ajout, sinon => Edition
  const AddEditEnterpriseScreen({super.key, this.enterpriseId});

  @override
  ConsumerState<AddEditEnterpriseScreen> createState() => _AddEditEnterpriseScreenState();
}

class _AddEditEnterpriseScreenState extends ConsumerState<AddEditEnterpriseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.enterpriseId != null) _loadExistingData();
  }

  void _loadExistingData() {
    final list = ref.read(enterpriseProvider).value ?? [];
    final ent = list.firstWhere((e) => e.id.toString() == widget.enterpriseId);
    _nameCtrl.text = ent.name;
    _phoneCtrl.text = ent.phone ?? '';
    _emailCtrl.text = ent.email ?? '';
    _addrCtrl.text = ent.address ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.enterpriseId == null ? "Nouvelle Entreprise" : "Modifier Infos")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildInput("Nom de l'entreprise *", _nameCtrl, Icons.business, true),
            const SizedBox(height: 16),
            _buildInput("Téléphone", _phoneCtrl, Icons.phone, false),
            const SizedBox(height: 16),
            _buildInput("Email", _emailCtrl, Icons.email, false),
            const SizedBox(height: 16),
            _buildInput("Adresse", _addrCtrl, Icons.map, false, maxLines: 3),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: const Color(0xFF2A85FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("ENREGISTRER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController ctrl, IconData icon, bool required, {int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      validator: required ? (v) => v!.isEmpty ? "Obligatoire" : null : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Logique d'envoi vers le provider
    // ... appel ref.read(enterpriseProvider.notifier).updateInfo(...)

    context.pop();
  }
}