import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'firebase_service.dart';
import '../models/product_model.dart';

class ProductApi {

  static Future<List<ProductModel>> fetchProducts() async {
    final token = await FirebaseService.getIdToken();
    final response = await http.get(Uri.parse(ApiConfig.listProductsUrl()),
        headers: {'Authorization':'Bearer $token'});

    final data = jsonDecode(response.body);
    if(data['ok']!=true) throw Exception('Erreur chargement produits');
    return (data['data'] as List).map((e)=>ProductModel.fromMap(e)).toList();
  }

  static Future<ProductModel> createProduct(ProductModel product) async {
    final token = await FirebaseService.getIdToken();
    var request = http.MultipartRequest('POST', Uri.parse(ApiConfig.createProductUrl()));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['name'] = product.name;
    request.fields['price'] = product.price.toString();
    request.fields['quantity'] = product.quantity.toString();
    request.fields['sku'] = product.sku;
    if(product.description!=null) request.fields['description'] = product.description!;
    if(product.imageUrl!=null) request.files.add(await http.MultipartFile.fromPath('image', product.imageUrl!));

    final response = await request.send();
    final body = await response.stream.bytesToString();
    final data = jsonDecode(body);
    if(data['ok']!=true) throw Exception('Erreur création produit');
    return product.copyWith(id:data['id'], imageUrl:data['image_url']);
  }
}
