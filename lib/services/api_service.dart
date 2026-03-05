import 'dart:convert';
import 'package:canteenapp/data_models/food_model.dart';
import 'package:canteenapp/utils/api_urls.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:canteenapp/data_models/user_model.dart'; // Assuming you have a UserModel for User details

class ApiService {
  // Base URL for your API
  static const String _baseUrl = ApiUrls.base;
  // 'http://localhost:8000'; // Replace with your actual Django backend URL
  // 'https://eight0z.onrender.com'; // Replace with your actual Django backend URL

  // Private constructor
  ApiService._privateConstructor();

  // Singleton instance
  static final ApiService _instance = ApiService._privateConstructor();

  // Factory constructor to return the singleton instance
  factory ApiService() {
    return _instance;
  }

  Future<List<UserCollege>?> fetchColleges() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/colleges/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseBody = json.decode(response.body);
        return responseBody
            .map((college) => UserCollege.fromJson(college))
            .toList();
      } else {
        print('Failed to fetch colleges: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching colleges: $e');
      return null;
    }
  }

  /// Fetches a list of canteens from the backend.
  /// Optionally filters by college ID.
  Future<List<Hostel>?> fetchHostel({int? collegeId}) async {
    try {
      Uri uri = Uri.parse('$_baseUrl/api/hostels/$collegeId/');
      if (collegeId != null) {
        // uri = uri.replace(queryParameters: {'college_id': collegeId});
      }

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseBody = json.decode(response.body);
        return responseBody.map((hostel) => Hostel.fromJson(hostel)).toList();
      } else {
        print('Failed to fetch canteens: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching canteens: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> requestOTP(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/otp/request/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'email': email}),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        print('API: Signup OTP sent successfully to $email');
        return {'success': true, 'message': responseBody['email']};
      } else {
        // print(
        //   'Failed to send signup OTP. Status code: ${response.statusCode}. Body: ${response.body}',
        // );
        return {'success': false, 'message': responseBody['email']};
      }
    } catch (e) {
      print('Network or other error sending signup OTP to $email: $e');
      return {'success': false};
    }
  }

  Future<Map<String, dynamic>?> verifyOTP(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/otp/verify/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'email': email, 'code': otp}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        print(
          'Failed to verify signup OTP. Status code: ${response.statusCode}. Body: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Network or other error verifying signup OTP for $email: $e');
      return null;
    }
  }

  /// Logs in an existing user using email and OTP.
  Future<Map<String, dynamic>?> login(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/login/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'email': email, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('API: User logged in for $email.');

        if (data.containsKey('access_token') &&
            data['access_token'] is String &&
            data.containsKey('refresh_token') &&
            data['refresh_token'] is String) {
          return data;
        } else {
          print('API: loginUser - Unexpected response format: $data');
          return null;
        }
      } else {
        print(
          'Failed to login user. Status code: ${response.statusCode}. Body: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Network or other error logging in user $email: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> signup({
    required String email,
    required String name,
    required String mobile,
    required DateTime? dob,
    required String? gender,
    required int collegeId,
    required int hostelId, // Assuming you have a hostel ID for hostel users
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/signup/student/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({
          'email': email,
          'name': name,
          'mobile': mobile,
          'dob': dob != null
              ? DateFormat('yyyy-MM-dd').format(dob)
              : '', // Send DOB in ISO 8601 format
          'gender': gender ?? '',
          'college_id': collegeId,
          'hostel_id':
              hostelId, // Assuming you have a hostel ID for hostel users
        }),
      );

      if (response.statusCode == 201) {
        // Expect 201 Created for successful signup
        final Map<String, dynamic> data = json.decode(response.body);
        print('API: User registration completed successfully. Response: $data');
        return data; // Contains access_token, refresh_token, username, user_id
      } else {
        print(
          'Failed to complete signup. Status code: ${response.statusCode}. Body: ${response.body}',
        );
        return null; // Return null on failure
      }
    } catch (e) {
      print('Error during complete signup: $e');
      return null; // Return null on error
    }
  }

  Future<Map<String, String>?> refreshToken(String refreshToken) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/token/refresh/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('API: Token refreshed successfully. Response: $data');
        if (data.containsKey('access_token') &&
            data['access_token'] is String &&
            data.containsKey('refresh_token') &&
            data['refresh_token'] is String) {
          return {
            'access_token': data['access_token'],
            'refresh_token': data['refresh_token'],
          };
        } else {
          print('API: refreshToken - Unexpected response format: $data');
          return null;
        }
      } else {
        print(
          'Failed to refresh token. Status code: ${response.statusCode}. Body: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Network or other error refreshing token: $e');
      return null;
    }
  }

  Future<User?> getUserDetails(String authToken) async {
    final Uri url = Uri.parse('$_baseUrl/api/profile/');

    try {
      final response = await http.get(
        // Changed to GET as profile is often a GET request for current user
        url,
        headers: <String, String>{
          'Authorization': 'Bearer $authToken', // Authenticate the request
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return User.fromJson(decoded);
        } else {
          print('Unexpected JSON structure: $decoded');
          return null;
        }
      } else if (response.statusCode == 404) {
        print('User not found or profile not accessible. Status code: 404');
        return null;
      } else {
        print(
          'Failed to fetch user details. Status code: ${response.statusCode}, Body: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Network or other error fetching user details: $e');
      return null;
    }
  }

  Future<bool?> updateUser({
    required User user,
    required String authToken,
  }) async {
    try {
      // Assuming your backend expects a PUT or PATCH request to update the profile
      // If profile endpoint handles both GET and PUT/PATCH for profile, this is good.
      final response = await http.put(
        // Or http.patch
        Uri.parse(
          '$_baseUrl/api/profile/update/',
        ), // Assuming /profile/ handles updates
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken', // Authenticate the request
        },
        body: json.encode({
          // Ensure these keys match your Django backend's expected fields for updating
          'name': user.name,
          'mobile': user.mobile,
          'dob': user.dob, // Handle nullable dob
          'gender': user.gender,
          'college_id':
              user.college?.id, // Assuming user.college holds the name
          'hostel_id': user.hostel?.id,
        }),
      );

      if (response.statusCode == 200) {
        print('API: User details updated successfully for ${user.email}');
        return true;
      } else {
        print(
          'Failed to update user details. Status code: ${response.statusCode}. Body: ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print('Error during updating user details: $e');
      return false;
    }
  }

  /// Logs out the user.
  /// Corresponds to Django URL: `path("logout/", views.logout_user, name="logout"),`
  Future<bool> logout(String authToken, String refreshToken) async {
    try {
      final response = await http.post(
        // Assuming logout is a POST request
        Uri.parse('$_baseUrl/api/logout/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $authToken', // Send token to invalidate
        },
        body: json.encode({"refresh": refreshToken}),
      );

      if (response.statusCode == 205) {
        print('API: User logged out successfully.');
        return true;
      } else {
        print(
          'Failed to logout user. Status code: ${response.statusCode}. Body: ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print('Network or other error logging out: $e');
      return false;
    }
  }

  Future<bool> deleteAccount(String? authToken, String? reason) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/delete-account/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $authToken', // Send token to invalidate
        },
        body: json.encode({
          "reason": reason == "" ? "No reason provided" : reason,
        }),
      );
      print("${response.body}");
      return json.decode(response.body)["success"] as bool;
    } catch (e) {
      print("failed to delete user.");
      return false;
    }
  }

  Future<Map<String, dynamic>?> updateCart(
    String authToken, {
    required String foodId,
    int? quantity, // For setting an absolute quantity
    int? quantityChange, // For incrementing/decrementing
  }) async {
    // Ensure at least one of quantity or quantityChange is provided
    if (quantity == null && quantityChange == null) {
      throw ArgumentError(
        'Either quantity or quantityChange must be provided.',
      );
    }
    // Prevent both from being provided if they have conflicting intentions.
    // If quantity is provided, it typically overrides quantityChange.
    if (quantity != null && quantityChange != null) {
      print(
        'Warning: Both quantity and quantityChange provided. "quantity" will take precedence.',
      );
    }

    try {
      final bodyData = <String, dynamic>{'food_id': foodId};
      if (quantity != null) {
        bodyData['quantity'] = quantity;
      } else if (quantityChange != null) {
        bodyData['quantity_change'] = quantityChange;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/cart/update/'), // Updated endpoint
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: json.encode(bodyData),
      );

      // Backend returns 200 for update/delete, 201 for create
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body);
      } else {
        print(
          'Failed to update cart (Status: ${response.statusCode}): ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Error updating cart: $e');
      return null;
    }
  }

  // New function to fetch user's cart
  Future<List<Map<String, dynamic>>?> fetchUserCart(String authToken) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/cart/get/'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);
        // Assuming your backend's fetch cart endpoint returns {'cart_items': [...]}
        return List<Map<String, dynamic>>.from(responseBody['cart_items']);
      } else {
        print('Failed to fetch cart data: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching cart data: $e');
      return null;
    }
  }

  // --- Unrelated functions (kept as is, using mock data or commented out HTTP calls) ---

  Future<List<Food>?> fetchFoodData(
    String authToken, {
    int? collegeId,
  }) async {
    try {
      // Build query parameters dynamically
      final queryParams = <String, String>{};
      if (collegeId != null) queryParams['college_id'] = collegeId.toString();

      Uri uri = Uri.parse(
        '$_baseUrl/api/menu/public/',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> categories = json.decode(response.body);
        List<Food> allFoods = [];

        for (var category in categories) {
          final List<dynamic> items = category['food_items'] ?? [];
          for (var item in items) {
            item['canteen_id'] = category['canteen_id']; // Set the owner ID from the category
            allFoods.add(Food.fromJson(item));
          }
        }

        // print("Successfully fetched food data with ${categories} items. When requested to ${uri}");

        return allFoods;
      } else {
        print('Failed to fetch food data: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching food data: $e');
      return null;
    }
  }

  Future<dynamic> fetchOrders(String authToken) async {
    try {
      // Remove the mock delay
      // await Future.delayed(const Duration(milliseconds: 100));

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/api/orders/overview/',
        ), // Assuming your orders endpoint is /orders/
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        // final List<dynamic> ordersJson = [
        //   responseData['active'],
        //   responseData['history'],
        // ];

        debugPrint('responseData: $responseData');
        return responseData;
      } else {
        print('Failed to fetch orders: ${response.body}');
        // You might want to throw an exception or return an empty list based on desired error handling
        return null; // Return null to indicate failure, consistent with other methods
      }
    } catch (e) {
      print('Error fetching orders: $e');
      return null; // Return null on network or parsing error
    }
  }

  /// Fetches the list of active preorder slots for a given canteen name.
  /// Requires a valid JWT access token.
  Future<List<dynamic>?> fetchSlotList(
    String authToken, {
    required String canteenName,
  }) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/upcoming-slots/',
      ).replace(queryParameters: {'canteen_name': canteenName});
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return data["slot_list"] as List<dynamic>;
      } else {
        print(
          'Failed to fetch slot list (Status:  [33m [1m${response.statusCode} [0m): ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Error fetching slot list: $e');
      return null;
    }
  }

  Future<String> fetchAd(String? authToken) async {
    try {
      final uri = Uri.parse('${ApiUrls.adAPIPath}');

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return data[0]["image"];
      } else {
        print(
          'Something went wrong, take a look at the response ${response.body}',
        );
        return '';
      }
    } catch (e) {
      print('Error fetching the ad $e');
      return '';
    }
  }

  Future<void> storeToken(String? authToken, String? fcm_token) async {
    try {
      final uri = Uri.parse('${ApiUrls.fcmTokenPath}');

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json',
        },
        body: json.encode({'token': fcm_token}),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        print(response.body);
      } else {
        print(
          'Something went wrong, take a look at the response ${response.body}',
        );
        // return ;
      }
    } catch (e) {
      print('Error while storing backend to server : $e');
      // return '';
    }
  }
}
