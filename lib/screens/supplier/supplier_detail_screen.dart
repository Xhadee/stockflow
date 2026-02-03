import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import crucial oublié
import 'package:go_router/go_router.dart';
// Remplace par tes vrais chemins d'accès :
import '../../providers/supplier_provider.dart';
import '../../models/supplier_model.dart';

class SupplierDetailsScreen extends ConsumerWidget {
  final String supplierId;
  const SupplierDetailsScreen({super.key, required this.supplierId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On écoute le provider des fournisseurs
    final supplierState = ref.watch(supplierProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Profil Fournisseur"),
        elevation: 0,
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _showDeleteDialog(context, ref),
          )
        ],
      ),
      body: supplierState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Erreur : $e")),
        data: (list) {
          // On cherche le fournisseur de manière sécurisée
          final s = list.cast<Supplier?>().firstWhere(
                (e) => e?.id.toString() == supplierId,
            orElse: () => null,
          );

          if (s == null) {
            return const Center(child: Text("Fournisseur introuvable"));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 30),
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blueAccent.withOpacity(0.1),
                    child: const Icon(Icons.business, size: 50, color: Colors.blueAccent),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.name,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),
                _buildDetailTile(Icons.phone, "Téléphone", s.phone ?? "Non renseigné"),
                _buildDetailTile(Icons.email, "Email", s.email ?? "Non renseigné"),
                _buildDetailTile(Icons.location_on, "Adresse", s.address ?? "Non renseigné"),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFD),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.blueAccent),
          title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          subtitle: Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
          ),
        ),
      ),
    );
  }

  // Dialogue de confirmation pour éviter les erreurs de suppression
  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer ?"),
        content: const Text("Voulez-vous vraiment supprimer ce fournisseur ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              _confirmDelete(context, ref);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) async {
    final success = await ref.read(supplierProvider.notifier).removeSupplier(int.parse(supplierId));
    if (success && context.mounted) {
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fournisseur supprimé"), backgroundColor: Colors.green),
      );
    }
  }
}