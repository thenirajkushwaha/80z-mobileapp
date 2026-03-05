class CartCharge {
  final String key;
  final String label;
  final double amount;
  final bool free;
  final String? note;
  final int orderIndex;

  CartCharge({
    required this.key,
    required this.label,
    required this.amount,
    required this.free,
    required this.orderIndex,
    this.note,
  });

  factory CartCharge.fromJson(Map<String, dynamic> json) {
    return CartCharge(
      key: json['key'],
      label: json['label'],
      amount: (json['amount'] as num).toDouble(),
      free: json['free'],
      orderIndex: json['order_index'],
      note: json['note'],
    );
  }
}
