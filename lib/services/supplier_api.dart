import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supplier_model.dart';

class SupplierService {
  final String baseUrl = 'http://10.0.2.2/stockflow';

  Future<List<Supplier>> fetchSuppliers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_suppliers.php'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['ok'] == true) {
          final List list = data['suppliers'];
          return list.map((json) => Supplier.fromJson(json)).toList();
        }
        throw Exception(data['message'] ?? 'Erreur lors de la récupération');
      }
      throw Exception('Erreur de connexion réseau');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<bool> createSupplier(Map<String, dynamic> supplierData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add_supplier.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(supplierData),
      );
      final data = jsonDecode(response.body);
      return data['ok'] == true;
    } catch (e) {
      return false;
    }
  }

  // --- NOUVELLE MÉTHODE : UPDATE ---
  Future<bool> updateSupplier(int id, Map<String, dynamic> supplierData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_supplier.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': id,
          ...supplierData, // Fusionne l'ID avec le reste des données
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print("Erreur updateSupplier: $e");
      return false;
    }
  }

  Future<bool> deleteSupplier(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/delete_supplier.php?id=$id'),
      );
      final data = jsonDecode(response.body);
      return data['ok'] == true;
    } catch (e) {
      return false;
    }
  }
}