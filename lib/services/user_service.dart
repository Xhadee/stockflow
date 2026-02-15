import 'package:http/http.dart' as http;
import 'dart:convert';

class UserService {
  // Remplace par ton IP (10.0.2.2 pour l'émulateur Android)
  static const String _baseUrl = 'http://10.0.2.2/stockflow';

  static Future<bool> syncUserToMySQL({
    required String uid,
    required String name,
    required String email,
    String role = 'Administrateur',
    int? enterpriseId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/user_save.php'),
        body: {
          'firebase_uid': uid,
          'name': name,
          'email': email,
          'role': role,
          if (enterpriseId != null) 'enterprise_id': enterpriseId.toString(),
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print("Erreur sync MySQL: $e");
      return false;
    }
  }
}