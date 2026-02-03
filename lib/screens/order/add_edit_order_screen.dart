// screens/order/add_edit_order_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/customer_provider.dart';

class AddEditOrderScreen extends ConsumerStatefulWidget {
  final String? orderId;
  const AddEditOrderScreen({super.key, this.orderId});

  @override
  ConsumerState<AddEditOrderScreen> createState() => _AddEditOrderScreenState();
}

class _AddEditOrderScreenState extends ConsumerState<AddEditOrderScreen> {
  String? _selectedCustomerId;
  final List<OrderItem> _items = [];
  bool _isLoading = false;

  // Calcul mémorisé pour éviter de recalculer si non nécessaire
  double get _totalAmount => _items.fold(0, (sum, item) => sum + item.totalPrice);

  @override
  Widget build(BuildContext context) {
    // On observe la liste des clients
    final customersAsync = ref.watch(customerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(widget.orderId == null ? 'Nouvelle Vente' : 'Modifier Vente',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'CLIENT'),
                  _buildCustomerSelector(customersAsync),
                  const SizedBox(height: 24),
                  const _SectionHeader(title: 'ARTICLES'),
                  RepaintBoundary(child: _buildItemsList()), // Isole le rendu du panier
                  const SizedBox(height: 12),
                  _buildAddItemButton(),
                ],
              ),
            ),
          ),
          _BottomValidation(
            total: _totalAmount,
            isLoading: _isLoading,
            isEnabled: _selectedCustomerId != null && _items.isNotEmpty,
            onValidate: _submitOrder,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSelector(AsyncValue customersAsync) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEEEEEE))
      ),
      child: customersAsync.when(
        data: (list) => DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedCustomerId,
            hint: const Text('Choisir un client'),
            isExpanded: true,
            items: list.map((c) => DropdownMenuItem(value: c.id.toString(), child: Text(c.name))).toList(),
            onChanged: (val) => setState(() => _selectedCustomerId = val),
          ),
        ),
        loading: () => const LinearProgressIndicator(),
        error: (_, __) => const Text('Erreur de chargement'),
      ),
    );
  }

  Widget _buildItemsList() {
    if (_items.isEmpty) return const _EmptyCartView();

    return Column(
      children: _items.asMap().entries.map((entry) {
        final idx = entry.key;
        final item = entry.value;
        return Card(
          key: ValueKey(item.productId + idx.toString()), // Aide Flutter à recycler le widget
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text('Produit #${item.productId}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}€'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${item.totalPrice.toStringAsFixed(2)}€', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                  onPressed: () => setState(() => _items.removeAt(idx)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAddItemButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showAddItemDialog(context),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('AJOUTER UN PRODUIT'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(context: context, builder: (context) => _AddItemDialog(
      onAdd: (item) => setState(() => _items.add(item)),
    ));
  }

  Future<void> _submitOrder() async {
    setState(() => _isLoading = true);
    try {
      final newOrder = Order(
        id: 0,
        customerId: int.parse(_selectedCustomerId!),
        totalAmount: _totalAmount,
        status: 'payé',
        createdAt: DateTime.now(),
        items: List.from(_items), // Copie de la liste pour la sécurité
      );

      await ref.read(orderProvider.notifier).addOrder(newOrder);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// --- SOUS-WIDGETS OPTIMISÉS (CONST) ---

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 4),
    child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.1)),
  );
}

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(30),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: const Column(
      children: [
        Icon(Icons.shopping_cart_outlined, color: Colors.grey, size: 30),
        SizedBox(height: 8),
        Text('Le panier est vide', style: TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    ),
  );
}

class _BottomValidation extends StatelessWidget {
  final double total;
  final bool isLoading;
  final bool isEnabled;
  final VoidCallback onValidate;

  const _BottomValidation({required this.total, required this.isLoading, required this.isEnabled, required this.onValidate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x0D000000), blurRadius: 15, offset: Offset(0, -5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total estimé', style: TextStyle(fontSize: 16, color: Colors.grey)),
              Text('${total.toStringAsFixed(2)} €', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.blueAccent)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: isEnabled && !isLoading ? onValidate : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A1A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('VALIDER LA VENTE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

// Séparation du Dialogue pour ne pas reconstruire l'écran entier à chaque frappe au clavier
class _AddItemDialog extends StatefulWidget {
  final Function(OrderItem) onAdd;
  const _AddItemDialog({required this.onAdd});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _idController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ajouter un produit'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _idController, decoration: const InputDecoration(labelText: 'ID Produit')),
          TextField(controller: _qtyController, decoration: const InputDecoration(labelText: 'Quantité'), keyboardType: TextInputType.number),
          TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Prix unitaire'), keyboardType: TextInputType.number),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        ElevatedButton(
          onPressed: () {
            final qty = int.tryParse(_qtyController.text) ?? 1;
            final price = double.tryParse(_priceController.text) ?? 0.0;
            widget.onAdd(OrderItem(id: 0, productId: _idController.text, quantity: qty, unitPrice: price, totalPrice: qty * price));
            Navigator.pop(context);
          },
          child: const Text('Ajouter'),
        ),
      ],
    );
  }
}