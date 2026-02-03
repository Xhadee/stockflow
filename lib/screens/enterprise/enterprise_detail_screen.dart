import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/enterprise_provider.dart';

class EnterpriseDetailScreen extends ConsumerWidget {
  final String enterpriseId;
  const EnterpriseDetailScreen({super.key, required this.enterpriseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(enterpriseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil Entreprise"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () => context.push('/edit-enterprise/$enterpriseId'),
          )
        ],
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Erreur: $e")),
        data: (list) {
          final ent = list.firstWhere((e) => e.id.toString() == enterpriseId);

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildHeader(ent.name, ent.logoUrl),
                const SizedBox(height: 30),
                _buildInfoSection(ent),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String name, String? logoUrl) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundImage: logoUrl != null ? NetworkImage(logoUrl) : null,
          child: logoUrl == null ? const Icon(Icons.storefront_rounded, size: 40) : null,
        ),
        const SizedBox(height: 16),
        Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInfoSection(dynamic ent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _infoTile(Icons.phone_android, "Téléphone", ent.phone),
          _infoTile(Icons.alternate_email, "Email", ent.email),
          _infoTile(Icons.location_on_outlined, "Adresse", ent.address),
          _infoTile(Icons.calendar_month_outlined, "Inscrit le", ent.createdAt.toString().split(' ')[0]),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String? value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value ?? "N/A", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          )
        ],
      ),
    );
  }
}