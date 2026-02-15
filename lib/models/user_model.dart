class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final int? enterpriseId;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.enterpriseId,
  });

  // --- 1. Pour Firebase (Déjà existant normalement) ---
  factory UserModel.fromFirebase(dynamic user) {
    return UserModel(
      uid: user.uid,
      name: user.displayName ?? "Sans nom",
      email: user.email ?? "",
      role: 'Vendeur', // Rôle par défaut si non spécifié
    );
  }

  // --- 2. Pour MySQL (C'est ce qui manque !) ✅ ---
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['firebase_uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Vendeur',
      phone: map['phone'],
      enterpriseId: map['enterprise_id'] != null
          ? int.parse(map['enterprise_id'].toString())
          : null,
    );
  }
}