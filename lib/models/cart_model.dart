class CartProductModel {
  const CartProductModel({
    required this.id,
    required this.name,
    required this.stock,
    this.image,
  });

  final int id;
  final String name;
  final int stock;
  final String? image;

  factory CartProductModel.fromJson(Map<String, dynamic> json) {
    return CartProductModel(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      stock: (json['stock'] as num? ?? 0).toInt(),
      image: json['image']?.toString(),
    );
  }
}

class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.quantity,
    required this.price,
    required this.lineTotal,
    required this.product,
  });

  final int id;
  final int quantity;
  final double price; // unit price
  final double lineTotal; // price * quantity (calculated by the server)
  final CartProductModel product;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: (json['id'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
      price: (json['price'] as num? ?? 0).toDouble(),
      lineTotal: (json['line_total'] as num? ?? 0).toDouble(),
      product: CartProductModel.fromJson(
        Map<String, dynamic>.from(json['product'] as Map),
      ),
    );
  }
}

class CartModel {
  const CartModel({
    required this.id,
    required this.items,
    required this.itemsCount,
    required this.total,
  });

  final int id;
  final List<CartItemModel> items;
  final int itemsCount; // total quantity — used for the nav badge
  final double total;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final list = json['items'] as List? ?? const [];
    return CartModel(
      id: (json['id'] as num).toInt(),
      items: list
          .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      itemsCount: (json['items_count'] as num? ?? 0).toInt(),
      total: (json['total'] as num? ?? 0).toDouble(),
    );
  }
}