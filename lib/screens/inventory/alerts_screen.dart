import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  List<dynamic> _alerts = [];
  bool _isLoading = true;
  String? _error;
  int _criticalAlerts = 0;
  int _warningAlerts = 0;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final url = Uri.parse('http://10.0.2.2/stockflow/alerts_list.php');
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['ok'] == true) {
        setState(() {
          _alerts = List.from(data['alerts']);
          _calculateAlertStats();
        });
      } else {
        setState(() {
          _error = data['message'] ?? 'Erreur lors du chargement';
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

  void _calculateAlertStats() {
    _criticalAlerts = _alerts.where((alert) {
      final current = alert['current_stock'] ?? 0;
      final threshold = alert['threshold'] ?? 5;
      return current == 0; // Rupture de stock
    }).length;

    _warningAlerts = _alerts.where((alert) {
      final current = alert['current_stock'] ?? 0;
      final threshold = alert['threshold'] ?? 5;
      return current > 0 && current <= threshold; // Stock faible
    }).length;
  }

  Color _getAlertColor(Map<String, dynamic> alert) {
    final current = alert['current_stock'] ?? 0;
    final threshold = alert['threshold'] ?? 5;

    if (current == 0) {
      return const Color(0xFFEB5757); // Rouge pour rupture
    } else if (current <= threshold * 0.5) {
      return const Color(0xFFF2994A); // Orange pour très faible
    } else {
      return const Color(0xFFF2C94C); // Jaune pour faible
    }
  }

  String _getAlertLevel(Map<String, dynamic> alert) {
    final current = alert['current_stock'] ?? 0;
    final threshold = alert['threshold'] ?? 5;

    if (current == 0) {
      return "RUPTURE DE STOCK";
    } else if (current <= threshold * 0.5) {
      return "STOCK TRÈS FAIBLE";
    } else {
      return "STOCK FAIBLE";
    }
  }

  String _getTimeAgo(String? dateString) {
    if (dateString == null) return "—";

    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return "il y'a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}";
      } else if (difference.inHours > 0) {
        return "il y'a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}";
      } else if (difference.inMinutes > 0) {
        return "il y'a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}";
      } else {
        return "à l'instant";
      }
    } catch (e) {
      return "—";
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
            _buildStatsOverview(),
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
          const Expanded(
            child: Text(
              "Alertes de Stock",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D1F),
              ),
            ),
          ),
          IconButton(
            onPressed: _loadAlerts,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: Color(0xFF2A85FF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Vue d'ensemble",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1D1F),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatCard(
                count: _criticalAlerts,
                label: "Ruptures",
                icon: Icons.cancel_outlined,
                color: const Color(0xFFEB5757),
              ),
              _buildStatCard(
                count: _warningAlerts,
                label: "Stocks faibles",
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFF2994A),
              ),
              _buildStatCard(
                count: _alerts.length,
                label: "Total alertes",
                icon: Icons.notifications_active_rounded,
                color: const Color(0xFF2A85FF),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required int count,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF6F767E),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    if (_alerts.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator.adaptive(
      onRefresh: _loadAlerts,
      color: const Color(0xFF2A85FF),
      backgroundColor: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _alerts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return _buildAlertCard(_alerts[index]);
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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
              onPressed: _loadAlerts,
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

  Widget _buildEmptyState() {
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
                Icons.check_circle_outline_rounded,
                size: 48,
                color: Color(0xFF6FCF97),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Aucune alerte",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1D1F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Tous vos produits ont un niveau de stock satisfaisant",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6F767E),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final String productName = alert['product_name'] ?? 'Produit inconnu';
    final int currentStock = alert['current_stock'] ?? 0;
    final int threshold = alert['threshold'] ?? 5;
    final String? lastMovement = alert['last_movement'];
    final String? category = alert['category_name'];
    final String productId = alert['product_id']?.toString() ?? '';
    final Color alertColor = _getAlertColor(alert);
    final String alertLevel = _getAlertLevel(alert);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: alertColor.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: alertColor.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge de niveau d'alerte
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: alertColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  alertLevel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: alertColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              // Icône d'alerte
              Icon(
                currentStock == 0
                    ? Icons.cancel_outlined
                    : Icons.warning_amber_rounded,
                color: alertColor,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Nom du produit et catégorie
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                productName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1D1F),
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (category != null && category.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.category_outlined,
                        size: 12,
                        color: const Color(0xFF6F767E).withOpacity(0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color(0xFF6F767E),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Indicateur de stock
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Stock actuel",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6F767E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$currentStock unités",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: alertColor,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        "Seuil d'alerte",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6F767E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$threshold unités",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1D1F),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Barre de progression
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (currentStock / (threshold * 2)).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: alertColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Dernier mouvement
          if (lastMovement != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 14,
                    color: const Color(0xFF6F767E).withOpacity(0.7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Dernier mouvement: ${_getTimeAgo(lastMovement)}",
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF6F767E).withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.go('/product-detail/$productId');
                  },
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text("Voir détails"),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(
                      color: const Color(0xFF2A85FF).withOpacity(0.3),
                    ),
                    foregroundColor: const Color(0xFF2A85FF),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push(
                      '/add-movement',
                      extra: {
                        'productId': productId,
                        'productName': productName,
                      },
                    );
                  },
                  icon: const Icon(Icons.add_business_outlined, size: 16),
                  label: const Text("Réapprovisionner"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A85FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}