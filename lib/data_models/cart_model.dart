
class CartItem {
  final String id;
  final int foodId;
  final int quantity;

  CartItem({
    required this.id,
    required this.foodId,
    required this.quantity,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      foodId: json['food_id'] as int,
      quantity: json['quantity'] as int,
    );
  }

  CartItem copyWith({
    String? id,
    int? foodId,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'food_id': foodId,
      'quantity': quantity,
    };
  }
}
