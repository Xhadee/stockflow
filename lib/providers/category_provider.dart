// providers/category_provider.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';

final categoryProvider = AsyncNotifierProvider<CategoryNotifier, List<CategoryModel>>(() {
  return CategoryNotifier();
});

class CategoryNotifier extends AsyncNotifier<List<CategoryModel>> {
  final String _baseUrl = 'http://10.0.2.2/stockflow';

  @override
  Future<List<CategoryModel>> build() async {
    return _fetchCategories();
  }

  // --- LIRE ---
  Future<List<CategoryModel>> _fetchCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories_list.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['ok'] == true) {
        final List list = data['data'];
        return list.map((e) => CategoryModel.fromJson(e)).toList();
      }
      throw data['message'];
    }
    throw 'Erreur serveur';
  }

  // --- CRÉER ---
  Future<void> addCategory(String name, String description) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await http.post(
        Uri.parse('$_baseUrl/categories_create.php'),
        body: json.encode({'name': name, 'description': description}),
      );
      final data = json.decode(response.body);
      if (data['ok'] == true) return _fetchCategories();
      throw data['message'];
    });
  }

  // --- MODIFIER ---
  Future<void> updateCategory(int id, String name, String description) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await http.post(
        Uri.parse('$_baseUrl/categories_update.php'),
        body: json.encode({'id': id, 'name': name, 'description': description}),
      );
      final data = json.decode(response.body);
      if (data['ok'] == true) return _fetchCategories();
      throw data['message'];
    });
  }

  // --- SUPPRIMER ---
  Future<void> deleteCategory(int id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await http.post(
        Uri.parse('$_baseUrl/categories_delete.php'),
        body: json.encode({'id': id}),
      );
      final data = json.decode(response.body);
      if (data['ok'] == true) return _fetchCategories();
      throw data['message'];
    });
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchCategories());
  }
}