import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class OrderApi {
  final String baseUrl;
  OrderApi({required this.baseUrl});

  /// Récupère la liste des commandes
  Future<List<Order>> getOrders() async {
    final response = await http.get(Uri.parse('$baseUrl/orders/order_list.php'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['ok'] == true) {
        return (data['orders'] as List).map((e) => Order.fromJson(e)).toList();
      }
    }
    throw Exception('Erreur lors du chargement des commandes');
  }

  /// Crée une nouvelle commande
  Future<Order> createOrder(Order order) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders/order_create.php'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(order.toJson()),
    );

    final data = json.decode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (data['ok'] == true && data['order'] != null) {
        return Order.fromJson(data['order']);
      }
      throw Exception(data['message'] ?? 'Erreur lors de la création');
    } else {
      throw Exception(data['message'] ?? 'Erreur serveur (${response.statusCode})');
    }
  }

  /// Met à jour le statut d'une commande (ex: de 'pending' à 'completed')
  Future<bool> updateOrderStatus(int orderId, String newStatus) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/order_update_status.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'order_id': orderId,
          'status': newStatus,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print("Erreur updateOrderStatus: $e");
      return false;
    }
  }

  /// Supprime une commande définitivement
  Future<bool> deleteOrder(int orderId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/order_delete.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'order_id': orderId,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print("Erreur deleteOrder: $e");
      return false;
    }
  }
}