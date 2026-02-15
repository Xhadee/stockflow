class ProductModel {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String sku;
  final String? description;
  final String? imageUrl;
  final int? categoryId; // Nouveau
  final int? supplierId; // Nouveau
  final String? categoryName; // Optionnel (pour l'affichage via Jointure SQL)
  final String? supplierName; // Optionnel (pour l'affichage via Jointure SQL)

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.sku,
    this.description,
    this.imageUrl,
    this.categoryId,
    this.supplierId,
    this.categoryName,
    this.supplierName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'sku': sku,
      'description': description,
      'image_url': imageUrl, // On utilise les noms snake_case du SQL
      'category_id': categoryId,
      'supplier_id': supplierId,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Produit Inconnu',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: map['quantity'] as int? ?? 0,
      sku: map['sku'] ?? '',
      description: map['description'],
      imageUrl: map['image_url'], // Correction du nom de clé
      categoryId: map['category_id'] != null ? int.parse(map['category_id'].toString()) : null,
      supplierId: map['supplier_id'] != null ? int.parse(map['supplier_id'].toString()) : null,
      categoryName: map['category_name'], // Récupéré via jointure SQL
      supplierName: map['supplier_name'], // Récupéré via jointure SQL
    );
  }

  ProductModel copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? sku,
    String? description,
    String? imageUrl,
    int? categoryId,
    int? supplierId,
    String? categoryName,
    String? supplierName,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      sku: sku ?? this.sku,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      supplierId: supplierId ?? this.supplierId,
      categoryName: categoryName ?? this.categoryName,
      supplierName: supplierName ?? this.supplierName,
    );
  }
}