class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.lineTotal,
  });

  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final double lineTotal;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: (json['product_id'] as num? ?? 0).toInt(),
      productName: (json['product_name'] ?? '').toString(),
      quantity: (json['quantity'] as num? ?? 0).toInt(),
      price: (json['price'] as num? ?? 0).toDouble(),
      lineTotal: (json['line_total'] as num? ?? 0).toDouble(),
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.status,
    required this.totalAmount,
    required this.paymentMethod,
    required this.items,
    this.note,
    this.createdAt,
    this.addressText,
  });

  final int id;
  final String status;
  final double totalAmount;
  final String paymentMethod;
  final String? note;
  final DateTime? createdAt;
  final String? addressText; // "street, city"
  final List<OrderItemModel> items;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    String? addressText;
    final address = json['address'];
    if (address is Map) {
      final street = (address['street'] ?? '').toString();
      final city = (address['city'] ?? '').toString();
      addressText = [street, city].where((s) => s.isNotEmpty).join(', ');
    }

    final list = json['items'] as List? ?? const [];

    return OrderModel(
      id: (json['id'] as num).toInt(),
      status: (json['status'] ?? 'pending').toString(),
      totalAmount: (json['total_amount'] as num? ?? 0).toDouble(),
      paymentMethod: (json['payment_method'] ?? 'cod').toString(),
      note: json['note']?.toString(),
      createdAt: DateTime.tryParse(
        (json['created_at'] ?? '').toString(),
      )?.toLocal(),
      addressText: addressText,
      items: list
          .map(
            (e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
    );
  }
}