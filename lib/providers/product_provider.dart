// providers/product_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart'; // Assure-toi que le chemin est correct

final productProvider = AsyncNotifierProvider<ProductNotifier, List<ProductModel>>(ProductNotifier.new);

class ProductNotifier extends AsyncNotifier<List<ProductModel>> {
  final String _baseUrl = 'http://10.0.2.2/stockflow';

  @override
  Future<List<ProductModel>> build() async {
    return _fetch();
  }

  Future<List<ProductModel>> _fetch() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/product_list.php'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['ok'] == true) {
          final List list = data['products'];
          // On transforme les Map JSON en objets ProductModel
          return list.map((json) => ProductModel.fromMap(json)).toList();
        }
      }
      return [];
    } catch (e) {
      // En cas d'erreur réseau ou de parsing, on renvoie une liste vide ou on laisse AsyncNotifier gérer l'erreur
      throw Exception("Erreur lors de la récupération des produits: $e");
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch());
  }

  // --- MÉTHODE UTILE POUR L'INVENTAIRE ---
  // Pour supprimer un produit directement depuis la liste
  Future<bool> deleteProduct(String id) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/product_delete.php'),
        body: jsonEncode({'id': id}),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);
      if (data['ok'] == true) {
        // Mise à jour locale immédiate pour éviter un refresh complet
        state = AsyncData(state.value!.where((p) => p.id != id).toList());
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}