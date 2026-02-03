import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider pour le nombre total de produits
final totalProductsProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('products')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

// Provider pour les alertes (Stock <= 5)
final stockAlertsProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('products')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.where((doc) {
      final data = doc.data();
      // Protection : si 'quantity' n'existe pas, on considère 0
      final int qty = data['quantity'] is int ? data['quantity'] : 0;
      return qty <= 5;
    }).length;
  });
});

// Provider pour les mouvements récents
// Provider pour les mouvements récents (Version sans erreur de tri)
final recentMovementsProvider = StreamProvider<List<QueryDocumentSnapshot>>((ref) {
  return FirebaseFirestore.instance
      .collection('stock_movements')
  // .orderBy('created_at', descending: true) <-- Commente cette ligne avec //
      .limit(10)
      .snapshots()
      .map((snapshot) => snapshot.docs);
});