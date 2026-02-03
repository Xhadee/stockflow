import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer_model.dart';
import '../services/customer_api.dart';

final customerProvider =
AsyncNotifierProvider<CustomerNotifier, List<CustomerModel>>(
  CustomerNotifier.new,
);

class CustomerNotifier extends AsyncNotifier<List<CustomerModel>> {
  late final CustomerApi _api;

  @override
  Future<List<CustomerModel>> build() async {
    _api = CustomerApi(
      baseUrl: 'http://192.168.56.1/stockflow',
    );
    return _api.getCustomers();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _api.getCustomers());
  }

  Future<void> add(CustomerModel customer) async {
    final created = await _api.createCustomer(customer);
    state = AsyncValue.data([...state.value!, created]);
  }

  Future<void> updated(CustomerModel customer) async {
    final updated = await _api.updateCustomer(customer);
    state = AsyncValue.data(
      state.value!
          .map((c) => c.id == updated.id ? updated : c)
          .toList(),
    );
  }

  Future<void> delete(String id) async {
    await _api.deleteCustomer(id);
    state = AsyncValue.data(
      state.value!.where((c) => c.id != id).toList(),
    );
  }

  Future<void> search(String query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
          () => _api.searchCustomers(query),
    );
  }
}
