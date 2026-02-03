import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'firebase_service.dart';

class StockApi {
  static Future<void> createMovement({
    required String productId,
    required String type,
    required int quantity,
    String? reason,
  }) async {
    final token = await FirebaseService.getIdToken();
    final response = await http.post(
      Uri.parse(ApiConfig.createStockMovementUrl()),
      headers: {'Authorization':'Bearer $token'},
      body: {
        'product_id': productId,
        'type': type,
        'quantity': quantity.toString(),
        if(reason!=null) 'reason': reason
      },
    );
    final data = jsonDecode(response.body);
    if(data['ok']!=true) throw Exception(data['message']);
  }
}
