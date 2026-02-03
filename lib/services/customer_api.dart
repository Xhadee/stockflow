import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/customer_model.dart';

class CustomerApi {
  final String baseUrl;

  CustomerApi({required this.baseUrl});

  Future<List<CustomerModel>> getCustomers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/customer_list.php'),
    );

    final data = json.decode(response.body);

    if (data['ok'] == true) {
      return (data['customers'] as List)
          .map((e) => CustomerModel.fromJson(e))
          .toList();
    } else {
      throw Exception(data['message'] ?? 'Erreur chargement clients');
    }
  }

  Future<CustomerModel> createCustomer(CustomerModel customer) async {
    final response = await http.post(
      Uri.parse('$baseUrl/customer_create.php'),
      body: customer.toJson(),
    );

    final data = json.decode(response.body);

    if (data['ok'] == true) {
      return CustomerModel.fromJson(data['customer']);
    } else {
      throw Exception(data['message'] ?? 'Erreur création client');
    }
  }

  Future<CustomerModel> updateCustomer(CustomerModel customer) async {
    final response = await http.post(
      Uri.parse('$baseUrl/customer_update.php'),
      body: customer.toJson(),
    );

    final data = json.decode(response.body);

    if (data['ok'] == true) {
      return CustomerModel.fromJson(data['customer']);
    } else {
      throw Exception(data['message'] ?? 'Erreur mise à jour client');
    }
  }

  Future<void> deleteCustomer(String id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/customer_delete.php'),
      body: {'id': id},
    );

    final data = json.decode(response.body);

    if (data['ok'] != true) {
      throw Exception(data['message'] ?? 'Erreur suppression client');
    }
  }

  Future<List<CustomerModel>> searchCustomers(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/customer_search.php?q=$query'),
    );

    final data = json.decode(response.body);

    if (data['ok'] == true) {
      return (data['customers'] as List)
          .map((e) => CustomerModel.fromJson(e))
          .toList();
    } else {
      throw Exception(data['message'] ?? 'Erreur recherche');
    }
  }
}
