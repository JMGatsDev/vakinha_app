class OrderModel {
  final int id;
  final String address;
  final List<({int productId, int amount})> items;

  /// Nulos nos pedidos feitos antes de a API guardar data e preço.
  final DateTime? createdAt;
  final double? total;

  OrderModel({
    required this.id,
    required this.address,
    required this.items,
    this.createdAt,
    this.total,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final products = map['products'] as List;
    return OrderModel(
      id: map['id'] as int,
      address: map['address'] as String,
      items: [
        for (final item in products)
          (productId: item['id'] as int, amount: item['amount'] as int),
      ],
      createdAt: DateTime.tryParse(map['created_at'] ?? '')?.toLocal(),
      total: products.any((item) => item['price'] == null)
          ? null
          : products.fold<double>(
              0, (sum, item) => sum + item['price'] * item['amount']),
    );
  }
}
