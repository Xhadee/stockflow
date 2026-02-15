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
    // Il est préférable d'utiliser le watch ici pour le service si celui-ci peut changer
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
      await refresh(); // Recharge la liste pour avoir l'ID généré par le serveur
    }
    return success;
  }

  // --- MÉTHODE DE MODIFICATION CORRIGÉE ---
  Future<bool> updateSupplier(int id, Map<String, dynamic> data) async {
    final success = await ref.read(supplierServiceProvider).updateSupplier(id, data);

    if (success && state.hasValue) {
      // On met à jour l'état local sans recharger toute la liste (optimisation UI)
      final currentSuppliers = state.value!;

      state = AsyncData(currentSuppliers.map((supplier) {
        if (supplier.id == id) {
          // On garde les valeurs existantes si les nouvelles sont nulles (??)
          // On préserve surtout le createdAt d'origine !
          return Supplier(
            id: id,
            name: data['name'] ?? supplier.name,
            phone: data['phone'] ?? supplier.phone,
            email: data['email'] ?? supplier.email,
            address: data['address'] ?? supplier.address,
            createdAt: supplier.createdAt, // Correction : On garde la date initiale
          );
        }
        return supplier;
      }).toList());
    }
    return success;
  }

  // Action pour supprimer un fournisseur
  Future<bool> removeSupplier(int id) async {
    final success = await ref.read(supplierServiceProvider).deleteSupplier(id);
    if (success && state.hasValue) {
      // Filtrage immédiat pour la fluidité
      state = AsyncData(state.value!.where((s) => s.id != id).toList());
    }
    return success;
  }
}