// screens/order/add_edit_order_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../../models/product_model.dart'; // ✅ IMPORT AJOUTÉ (indispensable)
import '../../providers/order_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/app_colors.dart';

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
  final _currencyFormat = NumberFormat('#,###', 'fr_FR');

  double get _totalAmount => _items.fold(0, (sum, item) => sum + item.totalPrice);

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => context.pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Text(
                widget.orderId == null ? 'Nouvelle vente' : 'Modifier la vente',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSectionHeader('CLIENT', Icons.person_outline_rounded),
                const SizedBox(height: 16),
                _buildCustomerCard(customersAsync),
                const SizedBox(height: 32),
                _buildSectionHeader('PANIER', Icons.shopping_bag_outlined),
                const SizedBox(height: 16),
                _buildItemsList(),
                const SizedBox(height: 16),
                _buildAddItemButton(),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomPanel(),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerCard(AsyncValue customersAsync) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: customersAsync.when(
        data: (list) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: DropdownButtonFormField<String>(
              value: _selectedCustomerId,
              hint: const Text('Sélectionner un client', style: TextStyle(color: AppColors.textGrey, fontSize: 15)),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textGrey),
              decoration: const InputDecoration(border: InputBorder.none),
              isExpanded: true,
              items: list.map<DropdownMenuItem<String>>((c) {
                return DropdownMenuItem<String>(
                  value: c.id.toString(),
                  child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedCustomerId = val),
            ),
          );
        },
        loading: () => const LinearProgressIndicator(),
        error: (err, _) => const Text('Erreur de chargement'),
      ),
    );
  }

  Widget _buildItemsList() {
    if (_items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: const Center(child: Text('Votre panier est vide')),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      itemBuilder: (context, idx) {
        final item = _items[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            title: Text(item.productName ?? 'Produit', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${item.quantity} × ${_currencyFormat.format(item.unitPrice)} F'),
            trailing: Text('${_currencyFormat.format(item.totalPrice)} F', style: const TextStyle(fontWeight: FontWeight.w900)),
            leading: IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
              onPressed: () => setState(() => _items.removeAt(idx)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddItemButton() {
    return InkWell(
      onTap: () => _showAddItemDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: const Center(child: Text('AJOUTER UN PRODUIT', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))),
      ),
    );
  }

  Widget _buildBottomPanel() {
    final bool canValidate = _selectedCustomerId != null && _items.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total panier', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${_currencyFormat.format(_totalAmount)} F', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: canValidate && !_isLoading ? _submitOrder : null,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('VALIDER LA VENTE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddItemModal(onAdd: (item) => setState(() => _items.add(item))),
    );
  }

  Future<void> _submitOrder() async {
    setState(() => _isLoading = true);
    try {
      final newOrder = Order(
        id: 0,
        customerId: int.parse(_selectedCustomerId!),
        totalAmount: _totalAmount,
        status: 'pending',
        createdAt: DateTime.now(),
        items: List.from(_items),
      );
      await ref.read(orderProvider.notifier).addOrder(newOrder);
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vente enregistrée !'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ✅ CORRECTION : Import manquant ajouté en haut du fichier
// import '../../models/product_model.dart';

class _AddItemModal extends ConsumerStatefulWidget {
  final Function(OrderItem) onAdd;
  const _AddItemModal({required this.onAdd});

  @override
  ConsumerState<_AddItemModal> createState() => _AddItemModalState();
}

class _AddItemModalState extends ConsumerState<_AddItemModal> {
  final _qtyController = TextEditingController(text: '1');
  ProductModel? _selectedProduct; // ✅ CORRECTION : Type correct
  final _currencyFormat = NumberFormat('#,###', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productProvider);

    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 20),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Ajouter un produit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 20),
          productsAsync.when(
            data: (products) => DropdownButtonFormField<ProductModel>( // ✅ CORRECTION : Type générique
              value: _selectedProduct,
              isExpanded: true,
              decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)
              ),
              hint: const Text("Choisir un produit"),
              items: products.map((p) => DropdownMenuItem<ProductModel>(
                  value: p,
                  child: Text("${p.name} (${p.quantity} dispo)") // ✅ CORRECTION : p.name au lieu de p['name']
              )).toList(),
              onChanged: (val) => setState(() => _selectedProduct = val),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const Text("Erreur de chargement"),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _qtyController,
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() {}),
            decoration: InputDecoration(
                labelText: 'Quantité',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)
            ),
          ),
          if (_selectedProduct != null) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total ligne:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${_currencyFormat.format((int.tryParse(_qtyController.text) ?? 0) * _selectedProduct!.price)} F', // ✅ CORRECTION : .price
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primary)),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.textDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
              ),
              onPressed: () {
                if (_selectedProduct == null) return;
                final qty = int.tryParse(_qtyController.text) ?? 1;

                widget.onAdd(OrderItem(
                  id: 0,
                  productId: _selectedProduct!.id.toString(), // ✅ CORRECTION : .id
                  productName: _selectedProduct!.name, // ✅ CORRECTION : .name
                  quantity: qty,
                  unitPrice: _selectedProduct!.price, // ✅ CORRECTION : .price
                  totalPrice: qty * _selectedProduct!.price,
                ));
                Navigator.pop(context);
              },
              child: const Text('AJOUTER AU PANIER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}