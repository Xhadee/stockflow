class CustomerModel {
  final String? id;
  final String name;
  final String phone;
  final String email;
  final String address;

  CustomerModel({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
    };
  }
}
