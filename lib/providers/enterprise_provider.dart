import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enterprise_model.dart';
import '../services/enterprise_api.dart';
import 'user_provider.dart';

// Le provider pour la liste des entreprises
final enterpriseProvider = AsyncNotifierProvider<EnterpriseNotifier, List<EnterpriseModel>>(() {
  return EnterpriseNotifier();
});

class EnterpriseNotifier extends AsyncNotifier<List<EnterpriseModel>> {
  // On instancie le service
  final _service = EnterpriseService();

  @override
  Future<List<EnterpriseModel>> build() async {
    // On surveille l'utilisateur sélectionné (vient de user_provider.dart)
    final user = ref.watch(selectedUserProvider);

    // Si pas d'utilisateur, liste vide
    if (user == null) {
      return [];
    }

    try {
      // ✅ Utilisation de user.uid (cohérent avec UserModel)
      return await _service.fetchEnterprises(user.uid);
    } catch (e) {
      rethrow;
    }
  }

  /// Méthode pour rafraîchir manuellement la liste
  Future<void> refresh() async {
    final user = ref.read(selectedUserProvider);
    if (user == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // ✅ Correction de .id en .uid ici aussi
      return await _service.fetchEnterprises(user.uid);
    });
  }

  /// Méthode pour ajouter une entreprise
  Future<void> addEnterprise(Map<String, String> fields, String? imagePath) async {
    final user = ref.read(selectedUserProvider);

    if (user == null) {
      state = AsyncValue.error("Session expirée", StackTrace.current);
      return;
    }

    state = const AsyncValue.loading();
    try {
      // Préparation des champs avec l'UID de l'utilisateur
      final Map<String, String> finalFields = Map.from(fields);

      // ✅ Correction de .id en .uid
      finalFields['user_id'] = user.uid;

      final success = await _service.createEnterprise(finalFields, imagePath);

      if (success) {
        // Invalidate provoque un rebuild automatique qui rappelle build()
        ref.invalidateSelf();
      } else {
        state = AsyncValue.error("Échec de la création", StackTrace.current);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}