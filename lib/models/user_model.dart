class UserModel {
  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.displayName,
    required this.email,
    this.photoUrl
  });

  // Pour transformer l'utilisateur Firebase en notre modèle local
  factory UserModel.fromFirebase(dynamic user) {
    return UserModel(
      id: user.uid,
      displayName: user.displayName ?? "Utilisateur",
      email: user.email ?? "",
      photoUrl: user.photoURL,
    );
  }
}