import 'order_item_model.dart';

class Order {
  final int id;
  final int customerId;
  final String? customerName;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.customerId,
    this.customerName,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.items,
  });




  Order copyWith({
    int? id,
    int? customerId,
    String? customerName,
    double? totalAmount,
    String? status,
    DateTime? createdAt,
    List<OrderItem>? items,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      // Sécurisation de l'ID : on vérifie si c'est null avant de transformer
      id: json['id'] != null
          ? (json['id'] is int ? json['id'] : int.parse(json['id'].toString()))
          : 0,

      // Sécurisation du Customer ID
      customerId: json['customer_id'] != null
          ? (json['customer_id'] is int
          ? json['customer_id']
          : int.parse(json['customer_id'].toString()))
          : 0,

      customerName: json['customer_name'],

      // Sécurisation du montant : double.tryParse évite les crashs si le format est mauvais
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,

      status: json['status'] ?? 'pending',

      // Sécurisation de la date : on utilise l'heure actuelle si created_at est absent
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),

      items: json['items'] != null
          ? (json['items'] as List).map((e) => OrderItem.fromJson(e)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'total_amount': totalAmount,
      'status': status,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}