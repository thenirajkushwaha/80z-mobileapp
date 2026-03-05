class OrderResponse {
  final String razorpayOrderId;
  final String orderId;
  final double amount;

  OrderResponse({
    required this.razorpayOrderId,
    required this.orderId,
    required this.amount,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      razorpayOrderId: json['razorpay_order_id'],
      orderId: json['order_id'],
      amount: double.parse(json['amount']),
    );
  }
}
