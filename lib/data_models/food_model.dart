class Food {
  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final String? description;
  final int canteenId;
  final int ownerId;
  final bool isLiveItem;
  int currentCartQuantity;
  final String category;
  final bool available;
  final int stockCount;
  final int prepTime;
  final bool isMrpFixed;
  final DateTime createdAt;
  final DateTime updatedAt;

  Food({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl = '',
    this.description,
    required this.canteenId,
    required this.ownerId,
    this.isLiveItem = true,
    this.currentCartQuantity = 0,
    required this.category,
    required this.available,
    required this.stockCount,
    required this.prepTime,
    required this.isMrpFixed,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as int,
      name: json['name'] as String,
      price: double.parse(json['price']),
      imageUrl: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      canteenId: json['canteen_id'] as int,
      ownerId: json['owner'] as int,
      category: json['category_name'] as String? ?? '',
      available: json['available'] as bool? ?? true,
      stockCount: json['stock_count'] as int? ?? 0,
      prepTime: json['prep_time'] as int? ?? 0,
      isMrpFixed: json['is_mrp_fixed'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}

double _parsePrice(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return double.tryParse(value.toString()) ?? 0.0;
}

class OrderItem {
  final int id;
  final String foodName;
  final int quantity;
  final double price;

  OrderItem({
    required this.id,
    required this.foodName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as int,
      foodName: json['food_name'] as String,
      quantity: json['quantity'] as int,
      price: _parsePrice(json['price']),
    );
  }
}

class Order {
  final int id; // numeric id from backend
  final String orderId; // "ORD-0-D7DB39"
  final String studentName;
  final String canteenName;
  final String status;
  final double subtotalPrice;
  final double deliveryCharge;
  final double totalPrice;
  final String mode; // dineIn / delivery
  final dynamic slot;
  final int? location;
  final String message;
  final String createdAt;
  final List<OrderItem> items;
  final String? deliveryTime; // nullable
  final String type;

  Order({
    required this.id,
    required this.orderId,
    required this.studentName,
    required this.canteenName,
    required this.status,
    required this.subtotalPrice,
    required this.deliveryCharge,
    required this.totalPrice,
    required this.mode,
    required this.slot,
    required this.location,
    required this.message,
    required this.createdAt,
    required this.items,
    required this.deliveryTime,
    required this.type,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      orderId: json['order_id'] as String,
      studentName: json['student_name'] as String,
      canteenName: json['canteen_name'] as String,
      status: json['status'] as String,
      subtotalPrice: _parsePrice(json['subtotal_price']),
      deliveryCharge: _parsePrice(json['delivery_charge']),
      totalPrice: _parsePrice(json['total_price']),
      mode: json['mode'] as String,
      slot: json['slot'],
      location: json['location'] as int?,
      message: json['message'] as String,
      createdAt: json['created_at'] as String,
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      deliveryTime: json['delivery_time']?.toString(),
      type: json['type'] as String,
    );
  }
}
