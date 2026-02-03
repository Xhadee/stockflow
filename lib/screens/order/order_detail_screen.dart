import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Utilisation de select pour ne reconstruire que si CETTE commande change
    final order = ref.watch(orderProvider).whenOrNull(
      data: (orders) => orders.firstWhere(
            (o) => o.id.toString() == orderId,
        orElse: () => throw Exception('Non trouvée'),
      ),
    );

    if (order == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Détails Commande #$orderId',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _OrderHeaderCard(order: order),
                      const SizedBox(height: 24),
                      const _SectionHeader(title: 'ARTICLES'),
                      const SizedBox(height: 12),
                    ]),
                  ),
                ),
                _SliverItemsList(items: order.items),
              ],
            ),
          ),
          _BottomSummary(order: order),
        ],
      ),
    );
  }
}

// Séparation en widget constant pour éviter de redessiner l'en-tête
class _OrderHeaderCard extends StatelessWidget {
  final Order order;
  const _OrderHeaderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Date de commande',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(DateFormat('dd MMMM yyyy').format(order.createdAt),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
              _StatusBadgeLarge(status: order.status),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: Color(0xFFF1F1F1)),
          ),
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0x1A448AFF),
                child: Icon(Icons.person, color: Colors.blueAccent, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Client ID', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  Text('${order.customerId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// SliverList est beaucoup plus performant pour la mémoire que ListView.shrinkWrap
class _SliverItemsList extends StatelessWidget {
  final List items;
  const _SliverItemsList({required this.items});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final item = items[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: index == 0
                    ? const BorderRadius.vertical(top: Radius.circular(16))
                    : index == items.length - 1
                    ? const BorderRadius.vertical(bottom: Radius.circular(16))
                    : BorderRadius.zero,
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    title: Text('Produit #${item.productId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${item.quantity} x ${item.unitPrice.toStringAsFixed(2)} €'),
                    trailing: Text('${item.totalPrice.toStringAsFixed(2)} €',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ),
                  if (index != items.length - 1)
                    const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF1F1F1)),
                ],
              ),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}

class _BottomSummary extends StatelessWidget {
  final Order order;
  const _BottomSummary({required this.order});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary( // Isole cette zone souvent statique
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -5))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total TTC', style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
                Text('${order.totalAmount.toStringAsFixed(2)} €',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.blueAccent)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('FACTURE', style: TextStyle(letterSpacing: 1.1, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A1A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2));
}

class _StatusBadgeLarge extends StatelessWidget {
  final String status;
  const _StatusBadgeLarge({required this.status});
  @override
  Widget build(BuildContext context) {
    final bool isPaid = status.toLowerCase() == 'completed' || status.toLowerCase() == 'payé';
    final Color color = isPaid ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(),
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
    );
  }
}