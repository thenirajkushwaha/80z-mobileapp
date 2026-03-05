// class SlotItem {
//   String foodId;
//   int? quantity;
//   double discountPrice;
//   double discountPercent;
//   int maxQuantity;
//   double price;

//   SlotItem({
//     required this.foodId,
//     required this.price,
//     this.quantity,
//     this.discountPrice = 0.0,
//     this.discountPercent = 0.0,
//     this.maxQuantity = 0,
//   });

//   factory SlotItem.fromJson(Map<String, dynamic> json) {
//     return SlotItem(
//       foodId: json['food_id'] as String,
//       price: (json['final_price'] as num).toDouble(),
//       quantity: json['quantity'] as int?,
//       discountPrice: (double.parse(json['discount_price'])).toDouble(),
//       discountPercent: (double.parse(json['discount_percent'])).toDouble(),
//       maxQuantity: json['max_qty_per_user'] ?? 0,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'foodId': foodId,
//       'price': price,
//       'quantity': quantity,
//       'discountPrice': discountPrice,
//       'discountPercent': discountPercent,
//       'maxQuantity': maxQuantity,
//     };
//   }
// }

// class Slot {
//   int id;
//   String name;
//   String slotStartTime;
//   String slotEndTime;
//   bool isOpen;
//   bool hasJoined;
//   int minutesLeft;
//   String pickupTime;
//   List<SlotItem> orderList;

//   Slot({
//     required this.id,
//     required this.name,
//     required this.slotStartTime,
//     required this.slotEndTime,
//     required this.isOpen,
//     required this.minutesLeft,
//     required this.pickupTime,
//     required this.orderList,
//     required this.hasJoined
//   });

//   factory Slot.fromJson(Map<String, dynamic> json) {
//     return Slot(
//       id: json['id'] as int,
//       name: json['name'] as String,
//       slotStartTime: json['order_start_time'] ?? '',
//       slotEndTime: json['order_end_time'] ?? '',
//       isOpen: json['is_open'] ?? false,
//       hasJoined: json['has_joined'] ?? false,
//       minutesLeft: json['opens_in_minutes'] ?? 0,
//       pickupTime: json['pickup_time'] ?? '',
//       orderList: (json['items'] as List<dynamic>)
//           .map((item) => SlotItem.fromJson(item))
//           .toList(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'slotStartTime': slotStartTime,
//       'slotEndTime': slotEndTime,
//       'isOpen': isOpen,
//       'minutesLeft': minutesLeft,
//       'pickupTime': pickupTime,
//       'items': orderList.map((item) => item.toJson()).toList(),
//     };
//   }

//   String getSlotTiming() {
//     return "$slotStartTime-$slotEndTime";
//   }
// }


class Slot {
  final int id;
  final String name;
  final String canteenName;
  final String deliveryTime;
  final double maxOrderLimit;
  final String slotType;

  Slot({
    required this.id,
    required this.name,
    required this.canteenName,
    required this.deliveryTime,
    required this.maxOrderLimit,
    required this.slotType,
  });

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: json['id'] as int,
      name: json['name'] as String,
      canteenName: json['canteen_name'] as String,
      deliveryTime: json['delivery_time'] as String,
      maxOrderLimit: double.parse(json['max_order_limit'].toString()),
      slotType: json['slot_type'] as String,
    );
  }
}
