// screens/order/order_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../utils/app_colors.dart';

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(orderProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // AppBar personnalisée
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                'Commandes',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: IconButton(
                  icon: const Icon(Icons.refresh_rounded, color: AppColors.primary, size: 22),
                  onPressed: () => ref.read(orderProvider.notifier).refresh(),
                ),
              ),
            ],
          ),

          // Contenu principal
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: orderState.when(
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 3,
                  ),
                ),
              ),
              error: (error, stack) => SliverFillRemaining(
                child: _buildErrorState(context, ref, error.toString()),
              ),
              data: (orders) => orders.isEmpty
                  ? const SliverFillRemaining(child: _EmptyState())
                  : _buildOrderList(orders, ref),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/orders/add'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        label: const Text(
          'Nouvelle vente',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildOrderList(List<Order> orders, WidgetRef ref) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: RepaintBoundary(
              child: _OrderCard(
                order: orders[index],
              ),
            ),
          );
        },
        childCount: orders.length,
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 80,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Oups ! Une erreur est survenue',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textGrey,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => ref.read(orderProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget pour l'état vide amélioré
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animation container
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, double scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.kpiOrange,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.kpiOrangeIcon.withOpacity(0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      size: 100,
                      color: AppColors.kpiOrangeIcon,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            const Text(
              'Aucune commande',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Commencez par créer votre première vente\net suivez toutes vos transactions ici',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textGrey,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => context.push('/orders/add'),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Nouvelle vente',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget pour la carte de commande avec menu contextuel
class _OrderCard extends ConsumerWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String dateFormatted = DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(order.createdAt);

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0.9, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => context.push('/orders/${order.id}'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLeadingIcon(),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.customerName ?? 'Commande #${order.id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: AppColors.textDark,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: AppColors.textGrey.withOpacity(0.6),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  dateFormatted,
                                  style: TextStyle(
                                    color: AppColors.textGrey.withOpacity(0.8),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Menu contextuel à 3 points
                      PopupMenuButton<String>(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.more_vert_rounded,
                            size: 18,
                            color: AppColors.textGrey,
                          ),
                        ),
                        onSelected: (value) {
                          if (value == 'status') {
                            _showStatusUpdateDialog(context, ref, order);
                          } else if (value == 'edit') {
                            context.push('/orders/edit/${order.id}');
                          } else if (value == 'delete') {
                            _showDeleteConfirmationDialog(context, ref, order);
                          }
                        },
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                          const PopupMenuItem<String>(
                            value: 'status',
                            child: Row(
                              children: [
                                Icon(Icons.update_rounded, size: 20, color: AppColors.primary),
                                SizedBox(width: 12),
                                Text('Changer le statut'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_rounded, size: 20, color: AppColors.primary),
                                SizedBox(width: 12),
                                Text('Modifier'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_rounded, size: 20, color: Colors.red),
                                SizedBox(width: 12),
                                Text('Supprimer', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.background),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCustomerInfo(),
                      _buildAmountAndStatus(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      builder: (context, double scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
    );
  }

  Widget _buildLeadingIcon() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.2),
            AppColors.primary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(
        Icons.receipt_long_rounded,
        color: AppColors.primary,
        size: 26,
      ),
    );
  }

  Widget _buildCustomerInfo() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 16,
            color: AppColors.textGrey,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          order.customerName?.split(' ').first ?? 'Client',
          style: const TextStyle(
            color: AppColors.textGrey,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountAndStatus() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            '${NumberFormat('#,###', 'fr_FR').format(order.totalAmount)} F',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _StatusBadge(status: order.status),
      ],
    );
  }

  // Dialogue de mise à jour du statut
  Future<void> _showStatusUpdateDialog(BuildContext context, WidgetRef ref, Order order) async {
    final currentStatus = order.status.toLowerCase().trim();

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.update_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Changer le statut',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusOption(
                context: context,
                status: 'pending',
                label: 'En attente',
                icon: Icons.pending_rounded,
                color: AppColors.statusPendingText,
                bgColor: AppColors.statusPendingBg,
                isSelected: currentStatus.contains('pending') || currentStatus.contains('attente'),
                onTap: () => _updateStatus(context, ref, order, 'pending'),
              ),
              const SizedBox(height: 8),
              _buildStatusOption(
                context: context,
                status: 'confirmed',
                label: 'Confirmé',
                icon: Icons.verified_rounded,
                color: AppColors.statusConfirmedText,
                bgColor: AppColors.statusConfirmedBg,
                isSelected: currentStatus.contains('confirmed') || currentStatus.contains('confirmé'),
                onTap: () => _updateStatus(context, ref, order, 'confirmed'),
              ),
              const SizedBox(height: 8),
              _buildStatusOption(
                context: context,
                status: 'completed',
                label: 'Livré',
                icon: Icons.check_circle_rounded,
                color: AppColors.statusDeliveredText,
                bgColor: AppColors.statusDeliveredBg,
                isSelected: currentStatus.contains('completed') || currentStatus.contains('livré') || currentStatus.contains('payé'),
                onTap: () => _updateStatus(context, ref, order, 'completed'),
              ),
              const SizedBox(height: 8),
              _buildStatusOption(
                context: context,
                status: 'cancelled',
                label: 'Annulé',
                icon: Icons.cancel_rounded,
                color: AppColors.kpiRedIcon,
                bgColor: AppColors.kpiRed,
                isSelected: currentStatus.contains('cancelled') || currentStatus.contains('annulé'),
                onTap: () => _updateStatus(context, ref, order, 'cancelled'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusOption({
    required BuildContext context,
    required String status,
    required String label,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? color : AppColors.textDark,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, Order order, String newStatus) async {
    Navigator.pop(context); // Fermer le dialogue de sélection de statut

    try {
      // CORRECTION : On utilise la méthode updateStatus que nous avons créée dans le notifier
      // Elle prend l'ID et le nouveau statut (String)
      await ref.read(orderProvider.notifier).updateStatus(order.id, newStatus);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Statut mis à jour avec succès'),
              ],
            ),
            backgroundColor: AppColors.statusDeliveredText, // Vert pour le succès
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(20),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.kpiRedIcon,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
  Future<void> _showDeleteConfirmationDialog(BuildContext context, WidgetRef ref, Order order) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Confirmer la suppression',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text('Voulez-vous vraiment supprimer la commande #${order.id} ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await ref.read(orderProvider.notifier).deleteOrder(order.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Commande supprimée'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }
}

// Widget pour le badge de statut amélioré
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final String cleanStatus = status.toLowerCase().trim();
    final (Color bgColor, Color textColor, IconData icon, String displayText) = _getStatusConfig(cleanStatus);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            displayText,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, IconData, String) _getStatusConfig(String status) {
    switch (status) {
      case 'paid':
      case 'payé':
      case 'completed':
      case 'livré':
        return (
        AppColors.statusDeliveredBg,
        AppColors.statusDeliveredText,
        Icons.check_circle_rounded,
        'LIVRÉ'
        );
      case 'pending':
      case 'en attente':
      case 'en_attente':
        return (
        AppColors.statusPendingBg,
        AppColors.statusPendingText,
        Icons.pending_rounded,
        'EN ATTENTE'
        );
      case 'confirmed':
      case 'confirmé':
        return (
        AppColors.statusConfirmedBg,
        AppColors.statusConfirmedText,
        Icons.verified_rounded,
        'CONFIRMÉ'
        );
      case 'cancelled':
      case 'annulé':
        return (
        AppColors.kpiRed,
        AppColors.kpiRedIcon,
        Icons.cancel_rounded,
        'ANNULÉ'
        );
      default:
        return (
        Colors.grey.shade100,
        AppColors.textGrey,
        Icons.help_rounded,
        status.toUpperCase()
        );
    }
  }
}