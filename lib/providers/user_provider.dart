import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

/// 🔹 Fournit l'instance Firebase Auth
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

/// 🔹 Écoute les changements d'état en temps réel (connexion/déconnexion)
/// Utile pour la redirection automatique dans GoRouter
final authStateChangesProvider = StreamProvider<User?>(
      (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

/// 🔹 Fournit l'utilisateur actuel converti en notre modèle local [UserModel]
/// Retourne null si aucun utilisateur n'est connecté
final selectedUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  return authState.maybeWhen(
    data: (user) => user != null ? UserModel.fromFirebase(user) : null,
    orElse: () => null,
  );
});

/// 🔹 Contrôleur pour gérer les actions d'authentification
final authControllerProvider = Provider((ref) => AuthController(ref));

class AuthController {
  final Ref ref;
  AuthController(this.ref);


  /// --- LOGIQUE D'INSCRIPTION ---
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCredential = await ref
          .read(firebaseAuthProvider)
          .createUserWithEmailAndPassword(email: email, password: password);

      // 1. Mise à jour du profil avec le nom de l'utilisateur
      await userCredential.user?.updateDisplayName(name);

      // 2. AJOUTE CETTE LIGNE ICI ✅
      // Elle force Firebase à rafraîchir les données locales de l'utilisateur
      await userCredential.user?.reload();

    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// --- LOGIQUE DE CONNEXION ---
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await ref
          .read(firebaseAuthProvider)
          .signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// --- LOGIQUE DE DÉCONNEXION ---
  Future<void> signOut() async {
    await ref.read(firebaseAuthProvider).signOut();
  }

  Future<void> resetPassword(String email) async {
    try {
      await ref.read(firebaseAuthProvider).sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// --- GESTION DES ERREURS FIREBASE ---
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return "Aucun utilisateur trouvé avec cet email.";
      case 'wrong-password':
        return "Mot de passe incorrect.";
      case 'email-already-in-use':
        return "Cet email est déjà utilisé par un autre compte.";
      case 'invalid-email':
        return "Le format de l'email est invalide.";
      case 'weak-password':
        return "Le mot de passe est trop court.";
      default:
        return "Une erreur d'authentification est survenue.";
    }
  }
}