class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.stock,
    required this.description,
    required this.price,
    required this.isAvailable,
    required this.isFeatured,
    required this.categoryId,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final int stock;
  final String? description;
  final double price;
  final bool isAvailable;
  final bool isFeatured;
  final int categoryId;
  final String? image;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      stock: json['stock'] as int,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      isAvailable: (json['is_available'] as int) == 1,
      isFeatured: (json['is_featured'] as int) == 1,
      categoryId: json['category_id'] as int,
      image: json['image'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stock': stock,
      'description': description,
      'price': price,
      'is_available': isAvailable ? 1 : 0,
      'is_featured': isFeatured ? 1 : 0,
      'category_id': categoryId,
      'image': image,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
