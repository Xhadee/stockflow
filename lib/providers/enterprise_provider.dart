import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enterprise_model.dart';
import '../services/enterprise_api.dart';
import 'user_provider.dart';

// Le provider pour la liste des entreprises
final enterpriseProvider = AsyncNotifierProvider<EnterpriseNotifier, List<EnterpriseModel>>(() {
  return EnterpriseNotifier();
});

class EnterpriseNotifier extends AsyncNotifier<List<EnterpriseModel>> {
  final _service = EnterpriseService();

  @override
  Future<List<EnterpriseModel>> build() async {
    // Dans build, on utilise watch pour réagir aux changements de connexion
    final user = ref.watch(selectedUserProvider);

    if (user == null) {
      print("DEBUG: Pas d'utilisateur connecté");
      return [];
    }

    print("DEBUG: Utilisateur détecté (${user.id}), appel API...");

    try {
      return await _service.fetchEnterprises(user.id);
    } catch (e) {
      print("DEBUG: Erreur API: $e");
      rethrow;
    }
  }

  Future<void> refresh() async {
    final user = ref.read(selectedUserProvider);
    if (user == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // On utilise ! car on a vérifié que user n'est pas null juste au-dessus
      return _service.fetchEnterprises(user!.id);
    });
  }

  Future<void> addEnterprise(Map<String, String> fields, String? imagePath) async {
    final user = ref.read(selectedUserProvider);

    if (user == null) {
      state = AsyncValue.error("Session expirée", StackTrace.current);
      return;
    }

    state = const AsyncValue.loading();
    try {
      // On crée une copie des champs en ajoutant l'ID de l'utilisateur
      final Map<String, String> finalFields = Map.from(fields);

      // On utilise user!.id pour garantir à Dart que l'ID existe
      finalFields['user_id'] = user!.id;

      final success = await _service.createEnterprise(finalFields, imagePath);

      if (success) {
        // Invalidate provoque un rebuild automatique via la méthode build()
        ref.invalidateSelf();
      } else {
        state = AsyncValue.error("Échec de la création", StackTrace.current);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}