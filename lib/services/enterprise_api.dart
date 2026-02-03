import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/enterprise_model.dart';

class EnterpriseService {
  final String baseUrl = 'http://10.0.2.2/stockflow';

  Future<List<Enterprise>> fetchEnterprises() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_enterprise.php'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['ok'] == true) {
          final List list = data['enterprises'];
          return list.map((json) => Enterprise.fromJson(json)).toList();
        }
        throw Exception(data['message'] ?? 'Erreur lors de la récupération');
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Impossible de contacter le serveur');
    }
  }

  Future<bool> updateEnterprise(Enterprise enterprise) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_enterprise.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(enterprise.toJson()),
      );
      final data = jsonDecode(response.body);
      return data['ok'] == true;
    } catch (e) {
      return false;
    }
  }
}