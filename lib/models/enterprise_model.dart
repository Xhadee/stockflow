class Enterprise {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? logoUrl;
  final DateTime createdAt;

  Enterprise({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.logoUrl,
    required this.createdAt,
  });

  // Transformation JSON -> Objet (Mémoire optimisée)
  factory Enterprise.fromJson(Map<String, dynamic> json) {
    return Enterprise(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      logoUrl: json['logo_url'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  // Transformation Objet -> JSON (Pour les envois API)
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'logo_url': logoUrl,
    'created_at': createdAt.toIso8601String(),
  };
}