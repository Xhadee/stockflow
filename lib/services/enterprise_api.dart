import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/enterprise_model.dart';

class EnterpriseService {
  // Remplace par ton IP locale (10.0.2.2 pour l'émulateur Android)
  static const String _baseUrl = 'http://10.0.2.2/stockflow';

  /// --- RÉCUPÉRATION FILTRÉE ---
  Future<List<EnterpriseModel>> fetchEnterprises(String userId) async {
    try {
      // ✅ On ajoute le paramètre user_id dans la requête GET
      final response = await http.get(
          Uri.parse('$_baseUrl/enterprise_list.php?user_id=$userId')
      ).timeout(const Duration(seconds: 10)); // Ajout d'un timeout pour éviter le chargement infini

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['ok'] == true) {
          return (data['data'] as List)
              .map((e) => EnterpriseModel.fromJson(e))
              .toList();
        }
        throw data['message'] ?? 'Erreur lors du chargement';
      }
      throw 'Erreur serveur (${response.statusCode})';
    } catch (e) {
      // On relance l'erreur pour que le provider puisse la capturer
      rethrow;
    }
  }

  /// --- CRÉATION ---
  Future<bool> createEnterprise(Map<String, String> fields, String? imagePath) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/enterprise_create.php'));

      // Les fields contiennent déjà le user_id injecté par le provider
      request.fields.addAll(fields);

      if (imagePath != null) {
        request.files.add(await http.MultipartFile.fromPath('logo', imagePath));
      }

      var streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print("Erreur création API: $e");
      return false;
    }
  }
}