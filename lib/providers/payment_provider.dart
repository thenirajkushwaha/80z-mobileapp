// 📌 payment_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/food_provider.dart';
import '../services/payment_service.dart';

class PaymentProvider with ChangeNotifier {
  late AuthProvider _authProvider;
  late CartProvider _cartProvider;
  late FoodProvider _foodProvider;

  PaymentProvider(AuthProvider auth, CartProvider cart, FoodProvider food) {
    _authProvider = auth;
    _cartProvider = cart;
    _foodProvider = food;
  }

  void update(AuthProvider auth, CartProvider cart, FoodProvider food) {
    _authProvider = auth;
    _cartProvider = cart;
    _foodProvider = food;
  }

  AuthProvider get auth => _authProvider;
  CartProvider get cart => _cartProvider;
  FoodProvider get food => _foodProvider;

  // -------------------------------------------------------------
  // 💳 MAIN PAYMENT FLOW
  // -------------------------------------------------------------
  Future<void> payNow(BuildContext context) async {
    try {
      // 1️⃣ Create order in backend
      final orderResponse = await PaymentService.createOrder(
        _authProvider.accessToken,
        _cartProvider.userCartItems,
        _foodProvider.foodItems.first.canteenId,
        _cartProvider.selectedSlotId,
        _authProvider.user?.hostel?.id ?? 0,
        _cartProvider.orderNote,
        _cartProvider.orderMode!,
      );

      final paymentData = orderResponse["payment"];

      final merchantOrderId = paymentData["merchant_order_id"];
      final uiToken = paymentData["ui_token"];

      if (merchantOrderId == null || uiToken == null) {
        debugPrint("❌ Missing payment fields from backend");
        throw Exception("Invalid payment response");
      }

      debugPrint("📦 Received Order + Payment from backend");
      debugPrint("merchant_order_id → $merchantOrderId");
      debugPrint("ui_token          → $uiToken");

      // 2️⃣ Prepare request body EXACTLY as PhonePe requires
      // const merchantId = "M23ZYGA7QIB15"; // REPLACE THIS
      final merchantId = paymentData["merchant_id"];
      final requestPayload = jsonEncode({
        "orderId": merchantOrderId,
        "merchantId": merchantId,
        "token": uiToken,
        "paymentMode": {"type": "PAY_PAGE"},
      });

      debugPrint("➡ PhonePe Request Payload:");
      debugPrint(requestPayload);
      
      // final isInstalled = await PhonePePaymentSdk.isPhonePeInstalled();

      // debugPrint("Does this works ${isInstalled}");

      // 3️⃣ Start PhonePe SDK Transaction
      final response = await PhonePePaymentSdk.startTransaction(
        requestPayload,
        "eightyz", // your deep link schema
      );

      debugPrint("📲 PhonePe Response → $response");

      // 4️⃣ Handle result
      if (response == null) {
        debugPrint("❌ PhonePe returned NULL");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Payment did not start.")),
          );
        }
        return;
      }

      final status = response["status"]?.toString() ?? "UNKNOWN";

      if (status == "SUCCESS") {
        debugPrint("🎉 Payment Success!");

        await _foodProvider.fetchFoodData();
        _cartProvider.emptyCart();

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Payment Successful!")));
        }
      } else {
        debugPrint("⚠️ Payment Failed: $status");

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Payment Failed: $status")));
        }
      }
    } catch (e) {
      debugPrint("💥 Payment Exception: $e");

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error starting payment.")),
        );
      }
    }
  }
}
