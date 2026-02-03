import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/enterprise_provider.dart';

class EnterpriseListScreen extends ConsumerWidget {
  const EnterpriseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enterpriseState = ref.watch(enterpriseProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text("Mes Entreprises", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: enterpriseState.when(
        data: (list) => list.isEmpty
            ? _buildEmptyState(context)
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final ent = list[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.business_rounded, color: Colors.blue),
                ),
                title: Text(ent.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(ent.email ?? "Aucun email"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/enterprise-details/${ent.id}'),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Erreur : $e")),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-enterprise'),
        label: const Text("Nouvelle Structure"),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF1A1D1F),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_center_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text("Aucune entreprise enregistrée", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}