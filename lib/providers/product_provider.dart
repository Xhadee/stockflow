// providers/product_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

final productProvider = AsyncNotifierProvider<ProductNotifier, List<dynamic>>(ProductNotifier.new);

class ProductNotifier extends AsyncNotifier<List<dynamic>> {
  @override
  Future<List<dynamic>> build() async => _fetch();

  Future<List<dynamic>> _fetch() async {
    final response = await http.get(Uri.parse('http://192.168.56.1/stockflow/product_list.php'));
    final data = jsonDecode(response.body);
    return data['ok'] == true ? data['products'] : [];
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch());
  }
}