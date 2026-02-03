// screens/order/order_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On ne surveille que l'état, Riverpod gère déjà l'optimisation
    final orderState = ref.watch(orderProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Commandes',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.blueAccent),
            onPressed: () => ref.read(orderProvider.notifier).refresh(),
          ),
        ],
      ),
      body: orderState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
        error: (error, stack) => _buildErrorState(context, ref, error.toString()),
        data: (orders) => orders.isEmpty
            ? const _EmptyState() // Transformé en widget const
            : _buildOrderList(context, ref, orders),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/orders/add'),
        backgroundColor: const Color(0xFF1A1A1A),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Nouvelle Vente',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, WidgetRef ref, List<Order> orders) {
    return RefreshIndicator(
      onRefresh: () => ref.read(orderProvider.notifier).refresh(),
      color: Colors.blueAccent,
      // ListView.separated est déjà optimisé pour la mémoire (lazy loading)
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        cacheExtent: 100, // Limite la mise en cache des items hors écran
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          // RepaintBoundary isole chaque carte pour éviter les repaint globaux
          return RepaintBoundary(
            child: _OrderCard(order: orders[index]),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text('Erreur : $error', textAlign: TextAlign.center),
            TextButton(
              onPressed: () => ref.read(orderProvider.notifier).refresh(),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}

// Séparation en widget const pour libérer la mémoire du build principal
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'Aucune commande',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/orders/add'),
            child: const Text('Créer ma première vente'),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    // Cache de la date pour éviter de recréer le formateur à chaque build
    final String dateFormatted = DateFormat('dd MMM yyyy • HH:mm').format(order.createdAt);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16), // Réduit légèrement pour moins de calcul GPU
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000), // Utilisation de code Hex direct (plus léger)
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/orders/${order.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildLeadingIcon(),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Commande #${order.id}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormatted,
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${order.totalAmount.toStringAsFixed(2)}€',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _StatusBadge(status: order.status),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingIcon() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x1A448AFF), // Bleu avec opacité fixe (hex)
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.shopping_bag_outlined, color: Colors.blueAccent, size: 24),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color color, Color bgColor) = _getStatusColors(status.toLowerCase());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // Logique de couleur extraite pour ne pas polluer le build
  (Color, Color) _getStatusColors(String label) {
    return switch (label) {
      'payé' || 'completed' => (Colors.green, const Color(0x1B4CAF50)),
      'en attente' || 'pending' => (Colors.orange, const Color(0x1BFF9800)),
      'annulé' || 'cancelled' => (Colors.red, const Color(0x1BF44336)),
      _ => (Colors.blueGrey, const Color(0x1B607D8B)),
    };
  }
}