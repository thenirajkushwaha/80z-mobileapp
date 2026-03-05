import 'cart_charge.dart';

class QuotedCart {
  final String currency;
  final double subtotal;
  final double deliveryFee;
  final double grandTotal;
  final List<CartCharge> charges;

  QuotedCart({
    required this.currency,
    required this.subtotal,
    required this.deliveryFee,
    required this.charges,
    required this.grandTotal,
  });

  factory QuotedCart.fromJson(Map<String, dynamic> json) {
    return QuotedCart(
      currency: json['currency'],
      subtotal: (json['items_subtotal'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num).toDouble(),
      grandTotal: (json['grand_total'] as num).toDouble(),
      charges: (json['charges'] as List)
          .map((item) => CartCharge.fromJson(item))
          .toList(),
    );
  }
}
