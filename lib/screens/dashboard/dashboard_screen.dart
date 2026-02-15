import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/enterprise_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Surveillance de l'état des entreprises
    final enterpriseState = ref.watch(enterpriseProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        title: const Text(
            "Vue d'ensemble",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: enterpriseState.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Text("Aucune entreprise enregistrée."),
            );
          }

          // Récupération des statistiques pour la première entreprise
          final enterpriseId = list.first.id;
          final statsAsync = ref.watch(dashboardStatsProvider(enterpriseId));

          return statsAsync.when(
            data: (stats) => RefreshIndicator(
              onRefresh: () => ref.refresh(dashboardStatsProvider(enterpriseId).future),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Statistiques",
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF18534F)
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- Grille des statistiques ---
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      childAspectRatio: 1.2,
                      children: [
                        _buildStatCard("Produits", stats.products.toString(), Icons.inventory_2, Colors.blue),
                        _buildStatCard("Alertes", stats.alerts.toString(), Icons.warning_amber_rounded, Colors.orange),
                        _buildStatCard("Entrées", stats.entries.toStringAsFixed(0), Icons.arrow_downward, Colors.green),
                        _buildStatCard("Sorties", stats.exits.toStringAsFixed(0), Icons.arrow_upward, Colors.red),
                      ],
                    ),

                    const SizedBox(height: 30),
                    const Text(
                        "Activités Récentes",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                    const SizedBox(height: 15),

                    // Ces items seront dynamisés plus tard avec un provider de mouvements
                    _buildActivityItem("Synchronisation", "Données à jour", "OK", Colors.blue),
                    _buildActivityItem("Seuils de stock", "Vérification auto", "Actif", Colors.purple),
                  ],
                ),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text("Erreur de chargement : $e")),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Erreur entreprise : $e")),
      ),
    );
  }

  /// 🔹 Widget pour les cartes de statistiques
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// 🔹 Widget pour les items d'activité
  Widget _buildActivityItem(String name, String type, String status, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(Icons.history, color: color, size: 20),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(type, style: const TextStyle(fontSize: 12)),
        trailing: Text(
          status,
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }
}