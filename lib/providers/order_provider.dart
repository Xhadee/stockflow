import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/order_api.dart';

final orderProvider = AsyncNotifierProvider<OrderNotifier, List<Order>>(OrderNotifier.new);

class OrderNotifier extends AsyncNotifier<List<Order>> {
  final OrderApi _api = OrderApi(baseUrl: 'http://10.0.2.2/stockflow');

  @override
  Future<List<Order>> build() async {
    return _api.getOrders();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _api.getOrders());
  }

  Future<void> addOrder(Order order) async {
    state = await AsyncValue.guard(() async {
      final newOrder = await _api.createOrder(order);
      final currentState = state.value ?? [];
      return [newOrder, ...currentState];
    });
  }

  /// Met à jour le statut d'une commande et rafraîchit l'UI localement
  Future<void> updateStatus(int orderId, String newStatus) async {
    state = await AsyncValue.guard(() async {
      final success = await _api.updateOrderStatus(orderId, newStatus);

      if (!success) throw Exception("Impossible de mettre à jour le statut sur le serveur");

      return state.value?.map((order) {
        if (order.id == orderId) {
          // Utilise copyWith si tu l'as ajouté au modèle, sinon recrée l'objet comme ceci :
          return Order(
            id: order.id,
            customerId: order.customerId,
            customerName: order.customerName,
            totalAmount: order.totalAmount,
            status: newStatus,
            createdAt: order.createdAt,
            items: order.items,
          );
        }
        return order;
      }).toList() ?? [];
    });
  }

  /// --- NOUVELLE MÉTHODE : SUPPRESSION ---
  Future<void> deleteOrder(int orderId) async {
    state = await AsyncValue.guard(() async {
      final success = await _api.deleteOrder(orderId);

      if (!success) throw Exception("Impossible de supprimer la commande sur le serveur");

      // On retourne la liste actuelle en filtrant (enlevant) la commande supprimée
      return state.value?.where((order) => order.id != orderId).toList() ?? [];
    });
  }
}