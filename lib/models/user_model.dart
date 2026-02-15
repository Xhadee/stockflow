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

  factory UserModel.fromFirebase(dynamic user) {
    return UserModel(
      // uid est l'identifiant unique de Firebase
      id: user.uid,
      // Si le nom est nul (ex: inscription par email), on prend le début de l'email
      displayName: user.displayName ?? user.email?.split('@')[0] ?? "Utilisateur",
      email: user.email ?? "",
      photoUrl: user.photoURL,
    );
  }
}