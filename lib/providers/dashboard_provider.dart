import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Modèle simple pour structurer les données du dashboard
class DashboardStats {
  final int products;
  final int alerts;
  final double entries;
  final double exits;

  DashboardStats({
    required this.products,
    required this.alerts,
    required this.entries,
    required this.exits,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      products: int.tryParse(json['products'].toString()) ?? 0,
      alerts: int.tryParse(json['alerts'].toString()) ?? 0,
      // On utilise double.tryParse car les SUM en SQL peuvent renvoyer des décimaux
      entries: double.tryParse(json['entries'].toString()) ?? 0.0,
      exits: double.tryParse(json['exits'].toString()) ?? 0.0,
    );
  }
}

/// 🔹 Provider qui récupère les statistiques en fonction de l'ID de l'entreprise
final dashboardStatsProvider = FutureProvider.family<DashboardStats, int>((ref, enterpriseId) async {

  // Utilise l'IP 10.0.2.2 pour l'émulateur Android
  final url = Uri.parse('http://10.0.2.2/stockflow/get_dashboard_stats.php?enterprise_id=$enterpriseId');

  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      // Si le PHP renvoie une clé 'error'
      if (data.containsKey('error')) {
        throw data['error'];
      }

      return DashboardStats.fromJson(data);
    } else {
      throw 'Erreur serveur (${response.statusCode})';
    }
  } catch (e) {
    // Capture les erreurs de connexion ou de parsing
    throw 'Impossible de charger les stats: $e';
  }
});