import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enterprise_model.dart';
import '../services/enterprise_api.dart';

// Provider pour le service (couche réseau)
final enterpriseServiceProvider = Provider((ref) => EnterpriseService());

// Provider pour l'état (couche UI)
final enterpriseProvider = AsyncNotifierProvider<EnterpriseNotifier, List<Enterprise>>(EnterpriseNotifier.new);

class EnterpriseNotifier extends AsyncNotifier<List<Enterprise>> {
  @override
  Future<List<Enterprise>> build() async {
    // On utilise le service pour récupérer les données initiales
    return ref.read(enterpriseServiceProvider).fetchEnterprises();
  }

  // Action pour rafraîchir manuellement les données
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() =>
        ref.read(enterpriseServiceProvider).fetchEnterprises()
    );
  }

  // Action pour mettre à jour les infos de l'entreprise
  Future<bool> updateInfo(Enterprise enterprise) async {
    final success = await ref.read(enterpriseServiceProvider).updateEnterprise(enterprise);
    if (success) {
      await refresh(); // Recharge les données après modification
    }
    return success;
  }
}