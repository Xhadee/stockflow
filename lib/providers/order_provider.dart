import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/order_api.dart';

final orderProvider = AsyncNotifierProvider<OrderNotifier, List<Order>>(OrderNotifier.new);

class OrderNotifier extends AsyncNotifier<List<Order>> {
  // On initialise l'API directement ici au lieu de le faire dans build()
  // Cela garantit qu'elle n'est créée qu'une seule fois à l'instanciation du Notifier.
  final OrderApi _api = OrderApi(baseUrl: 'http://192.168.56.1/stockflow');

  @override
  Future<List<Order>> build() async {
    // build() se contente maintenant de retourner les données
    return _api.getOrders();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    // Utilisation de guard pour capturer proprement les erreurs
    state = await AsyncValue.guard(() => _api.getOrders());
  }

  Future<void> addOrder(Order order) async {
    // On peut utiliser AsyncValue.guard ici aussi pour plus de sécurité
    state = await AsyncValue.guard(() async {
      final newOrder = await _api.createOrder(order);
      // On ajoute la nouvelle commande au début de la liste actuelle
      return [newOrder, ...?state.value];
    });
  }
}