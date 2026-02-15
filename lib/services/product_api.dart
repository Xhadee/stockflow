import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'firebase_service.dart';
import '../models/product_model.dart';

class ProductApi {

  static Future<List<ProductModel>> fetchProducts() async {
    final token = await FirebaseService.getIdToken();
    final response = await http.get(
        Uri.parse(ApiConfig.listProductsUrl()),
        headers: {'Authorization': 'Bearer $token'}
    );

    final data = jsonDecode(response.body);
    // Note : Vérifie si ton PHP renvoie 'products' ou 'data' (ton provider disait 'products')
    if (data['ok'] != true) throw Exception(data['message'] ?? 'Erreur chargement produits');

    final List list = data['products'] ?? data['data'] ?? [];
    return list.map((e) => ProductModel.fromMap(e)).toList();
  }

  static Future<ProductModel> createProduct(ProductModel product) async {
    final token = await FirebaseService.getIdToken();
    var request = http.MultipartRequest('POST', Uri.parse(ApiConfig.createProductUrl()));

    request.headers['Authorization'] = 'Bearer $token';

    // Champs de base
    request.fields['name'] = product.name;
    request.fields['price'] = product.price.toString();
    request.fields['quantity'] = product.quantity.toString();
    request.fields['sku'] = product.sku;

    // AJOUT : Catégorie et Fournisseur
    if (product.categoryId != null) {
      request.fields['category_id'] = product.categoryId.toString();
    }
    if (product.supplierId != null) {
      request.fields['supplier_id'] = product.supplierId.toString();
    }

    if (product.description != null) {
      request.fields['description'] = product.description!;
    }

    // Gestion de l'image (si c'est un chemin de fichier local)
    if (product.imageUrl != null && !product.imageUrl!.startsWith('http')) {
      request.files.add(await http.MultipartFile.fromPath('image', product.imageUrl!));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final data = jsonDecode(response.body);
    if (data['ok'] != true) throw Exception(data['message'] ?? 'Erreur création produit');

    // On retourne le produit avec l'ID et l'image générés par le serveur
    return product.copyWith(
        id: data['id'].toString(),
        imageUrl: data['image_url']
    );
  }
}