import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/supplier_model.dart';
import '../services/supplier_api.dart';

// Provider pour le service (couche réseau)
final supplierServiceProvider = Provider((ref) => SupplierService());

// Provider pour l'état (couche UI)
final supplierProvider = AsyncNotifierProvider<SupplierNotifier, List<Supplier>>(SupplierNotifier.new);

class SupplierNotifier extends AsyncNotifier<List<Supplier>> {
  @override
  Future<List<Supplier>> build() async {
    return ref.read(supplierServiceProvider).fetchSuppliers();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() =>
        ref.read(supplierServiceProvider).fetchSuppliers()
    );
  }

  // Action pour ajouter un fournisseur
  Future<bool> addSupplier(Map<String, dynamic> data) async {
    final success = await ref.read(supplierServiceProvider).createSupplier(data);
    if (success) {
      await refresh();
    }
    return success;
  }

  // Action pour supprimer un fournisseur
  Future<bool> removeSupplier(int id) async {
    final success = await ref.read(supplierServiceProvider).deleteSupplier(id);
    if (success) {
      // Optionnel : Mise à jour locale immédiate pour plus de fluidité
      state = AsyncData(state.value!..removeWhere((s) => s.id == id));
    }
    return success;
  }
}