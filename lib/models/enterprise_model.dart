class EnterpriseModel {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? logoUrl;
  final DateTime createdAt;

  EnterpriseModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.logoUrl,
    required this.createdAt,
  });

  factory EnterpriseModel.fromJson(Map<String, dynamic> json) {
    return EnterpriseModel(
      id: int.parse(json['id'].toString()),
      name: json['name'].toString(),
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      logoUrl: json['logo_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'logo_url': logoUrl,
  };
}