import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class OrderApi {
  final String baseUrl;
  OrderApi({required this.baseUrl});

  Future<List<Order>> getOrders() async {
    final response = await http.get(Uri.parse('$baseUrl/get_orders.php'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['ok'] == true) {
        return (data['orders'] as List).map((e) => Order.fromJson(e)).toList();
      }
    }
    throw Exception('Erreur lors du chargement des commandes');
  }

  Future<Order> createOrder(Order order) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add_order.php'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'customer_id': order.customerId,
        'total_amount': order.totalAmount,
        'items': order.items.map((i) => {
          'product_id': i.productId,
          'quantity': i.quantity,
          'unit_price': i.unitPrice,
        }).toList(),
      }),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200 && data['ok'] == true) {
      return Order.fromJson(data['order']);
    }
    throw Exception(data['message'] ?? 'Erreur lors de la création');
  }
}