import 'dart:convert';
import 'package:canteenapp/data_models/cart_model.dart';
import 'package:canteenapp/data_models/slot_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';

import 'package:canteenapp/data_models/order_response_model.dart';
import '../utils/api_urls.dart'; // Replace with your actual URL utility

class PaymentService {
  /// Initialize PhonePe SDK (call once on app startup / login flow)
  static Future<bool> initSDK({
    required String environment,
    required String merchantId,
    required String flowId,
    bool enableLogging = false,
  }) async {
    try {
      final bool success = await PhonePePaymentSdk.init(
        environment,
        merchantId,
        flowId,
        enableLogging,
      );
      debugPrint('PhonePe SDK init result: $success');
      return success;
    } catch (e) {
      debugPrint('PhonePe init error: $e');
      return false;
    }
  }

  /// Start PhonePe payment using standard checkout payload (PhonePe expects a JSON string)
  /// - merchantId: same merchantId used in initSDK
  /// - merchantOrderId: phonepe-generated orderId or your merchant order id returned by backend (use what backend returns)
  /// - uiToken: token/order token returned by PhonePe create order API (backend should return this)
  /// - appSchema: your app deep-link scheme (e.g., "eightyz" or your app id)
  static Future<Map<String, dynamic>?> startPayment({
    required String merchantId,
    required String merchantOrderId,
    required String uiToken,
    required String appSchema,
  }) async {
    try {
      // Build payload exactly as PhonePe docs show for Standard Checkout
      final Map<String, dynamic> payload = {
        "orderId": merchantOrderId,
        "merchantId": merchantId,
        "token": uiToken,
        "paymentMode": {"type": "PAY_PAGE"},
      };

      final String requestJson = jsonEncode(payload);

      debugPrint("➡ PhonePe request JSON: $requestJson");

      final response = await PhonePePaymentSdk.startTransaction(
        requestJson,
        appSchema,
      );

      // response is a Map<dynamic,dynamic> from the native SDK; convert to Map<String,dynamic>
      if (response == null) return null;
      return Map<String, dynamic>.from(response.map((k, v) => MapEntry(k.toString(), v)));
    } catch (e) {
      debugPrint("PhonePe startTransaction error: $e");
      return null;
    }
  }

  // -----------------------------
  // Backend order creation (unchanged)
  // -----------------------------
  static Future<Map<String, dynamic>> createOrder(
    String? token,
    List<CartItem> cartItem,
    int canteenId,
    int slot_id,
    int location_id,
    String? message,
    String orderMode,
  ) async {
    final url = Uri.parse(ApiUrls.pay); // e.g., https://yourdomain.com/api/payment/place_order/

    final body = json.encode(
      (slot_id == -1)
          ? {
              "mode": orderMode,
              "canteen_id": canteenId,
              "location": location_id,
              "message": message,
              "items": cartItem.map((item) => item.toJson()).toList(),
            }
          : {
              "mode": orderMode,
              "canteen_id": canteenId,
              "slot": slot_id,
              "location": location_id,
              "message": message,
              "items": cartItem.map((item) => item.toJson()).toList(),
            },
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> data = json.decode(response.body);
      return data;
    } else {
      throw Exception('Failed to create order: ${response.statusCode} ${response.body}');
    }
  }

  // -----------------------------
  // Verify payment - placeholder (your implementation may vary)
  // -----------------------------
  static Future<bool> verifyPayment({
    required String token,
    required String razorpayOrderId,
    required String paymentId,
    required String signature,
  }) async {
    final url = Uri.parse(ApiUrls.pay);

    final body = json.encode({
      "razorpay_order_id": razorpayOrderId,
      "razorpay_payment_id": paymentId,
      "razorpay_signature": signature,
    });

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data["status"] == "Payment successful";
    } else {
      final error = json.decode(response.body);
      throw Exception("Payment verification failed: ${error["error"] ?? "Unknown error"}");
    }
  }

  // -----------------------------
  // Utilities (slots / quote)
  // -----------------------------
  static Future<List<Slot>> fetchSlots(String? token, int locationId) async {
    final url = Uri.parse("${ApiUrls.slots}?location_id=$locationId");

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      debugPrint("Fetched slots: $data");
      return data.map((item) => Slot.fromJson(item)).toList();
    } else {
      throw Exception('Failed to fetch slots: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> quoteCart(
    String? token,
    List<CartItem> cartItems,
    String? mode,
    int canteen_id,
    int slot_id,
    int location_id,
  ) async {
    final url = Uri.parse(ApiUrls.quote);

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(
        (slot_id == -1)
            ? {
                "mode": mode ?? "delivery",
                "canteen_id": canteen_id,
                "location_id": location_id,
                "items": cartItems.map((item) => item.toJson()).toList(),
              }
            : {
                "mode": mode ?? "delivery",
                "canteen_id": canteen_id,
                "slot_id": slot_id,
                "location_id": location_id,
                "items": cartItems.map((item) => item.toJson()).toList(),
              },
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data["invalid_food_ids"] != null) {
        return {"missing": true, "items": data["invalid_food_ids"]};
      } else if (data["items_subtotal"] != null) {
        return Map<String, dynamic>.from(data);
      }
      debugPrint("Quoted cart: $data");
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception('Failed to quote cart: ${response.body}');
    }
  }

  static Future<void> reportFailure({
    required String token,
    String? razorpayOrderId,
    required int code,
    required String message,
    dynamic error,
  }) async {
    final url = Uri.parse(ApiUrls.paymentFailure);
    final body = {
      "razorpay_order_id": razorpayOrderId,
      "code": code.toString(),
      "message": message,
      "error": error,
    };

    await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );
  }
}