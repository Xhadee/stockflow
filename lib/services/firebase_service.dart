// ============================================================================
// FICHIER : lib/services/firebase_service.dart
// ============================================================================
// Ce service centralise toutes les interactions avec Firebase Auth
// Compatible Flutter 3.38 + firebase_auth 5.7.0
// ============================================================================

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  // Instance FirebaseAuth
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ========================================================================
  // 1. INITIALISATION DE FIREBASE
  // ========================================================================
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }

  // ========================================================================
  // 2. SIGN UP (Inscription avec email + mot de passe)
  // ========================================================================
  static Future<User?> signUp(String email, String password) async {
    try {
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      throw Exception('Erreur inconnue : $e');
    }
  }

  // ========================================================================
  // 3. SIGN IN (Connexion avec email + mot de passe)
  // ========================================================================
  static Future<User?> signIn(String email, String password) async {
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } catch (e) {
      throw Exception('Erreur inconnue : $e');
    }
  }

  // ========================================================================
  // 4. SIGN OUT (Déconnexion)
  // ========================================================================
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // ========================================================================
  // 5. GET CURRENT USER
  // ========================================================================
  static User? get currentUser => _auth.currentUser;

  // ========================================================================
  // 6. GET ID TOKEN (pour envoyer au backend)
  // ========================================================================
  static Future<String?> getIdToken() async {
    final user = _auth.currentUser;
    if (user != null) {
      return await user.getIdToken();
    }
    return null;
  }

  // ========================================================================
  // 7. RESET PASSWORD
  // ========================================================================
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  // ========================================================================
  // 8. Gestion des erreurs Firebase
  // ========================================================================
  static String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'user-disabled':
        return 'Cet utilisateur a été désactivé.';
      case 'user-not-found':
        return 'Utilisateur non trouvé.';
      case 'wrong-password':
        return 'Mot de passe incorrect.';
      case 'email-already-in-use':
        return 'Cette adresse email est déjà utilisée.';
      case 'operation-not-allowed':
        return 'Opération non autorisée.';
      case 'weak-password':
        return 'Le mot de passe est trop faible.';
      default:
        return 'Erreur Firebase : ${e.message}';
    }
  }
}
