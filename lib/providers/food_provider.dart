// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:canteenapp/services/api_service.dart';
import 'package:canteenapp/providers/auth_provider.dart';
import 'package:canteenapp/data_models/food_model.dart';
import 'package:canteenapp/data_models/slot_model.dart';
import 'package:provider/provider.dart';

// NOTE: Data model classes (e.g., Food, Order) should be defined in lib/models or lib/data_models and imported here, not defined in this provider file.

class FoodProvider with ChangeNotifier {
  late AuthProvider _authProvider;

  final ApiService _apiService = ApiService();
  List<Food> _foodItems = [];

  // FoodProvider(AuthProvider auth) {
  //   _authProvider = auth;
  // }

  void update(AuthProvider auth) {
    _authProvider = auth;
  }

  // Menu Page Date
  final List<String> _liveItems = [];
  final List<String> _preItems = [];

  // Orders page
  List<Order> _orders = [];
  List<Order> _orderHistory = [];
  List<Order> get orderHistory => _orderHistory;
  List<Slot> _slots = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Food> get foodItems => _foodItems;

  List<String> get liveItems => _liveItems;
  List<String> get preItems => _preItems;

  List<Order> get orders => _orders;
  List<Slot> get slots => _slots;

  bool get isLoading => _isLoading;

  /// Fetches food data from the API.
  Future<void> fetchFoodData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Use accessToken from AuthProvider
    final accessToken = _authProvider.accessToken;

    if (accessToken == null) {
      _errorMessage = 'Authentication token missing. Please log in.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final foodData = await _apiService.fetchFoodData(
        accessToken,
        collegeId: _authProvider.user?.college?.id,
      );
      if (foodData != null) {
        // Convert each map to a Food object
        _foodItems = foodData;
      } else {
        _errorMessage = 'Failed to load Canteen items.';
      }
    } catch (e) {
      _errorMessage = 'Error fetching Canteen data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // fetching the slots
  Future<void> fetchSlots(BuildContext context, String? canteenName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Use accessToken from AuthProvider
    final accessToken = authProvider.accessToken;

    if (accessToken == null) {
      _errorMessage = 'Authentication token missing. Please log in.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final slotsData = await _apiService.fetchSlotList(
        accessToken,
        canteenName: canteenName!,
      );

      if (slotsData != null) {
        // Check for null instead of empty list for API response
        _slots = slotsData.map((value) {
          return Slot.fromJson(value);
        }).toList();
        print(_slots);
      } else {
        _errorMessage = 'Failed to load orders.';
      }
    } catch (e) {
      _errorMessage = 'Error fetching orders: $e';
      print(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches orders for the Orders page.
  Future<void> fetchOrders(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Use accessToken from AuthProvider
    final accessToken = authProvider.accessToken;

    if (accessToken == null) {
      _errorMessage = 'Authentication token missing. Please log in.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final ordersData = await _apiService.fetchOrders(accessToken);
      if (ordersData != null && ordersData.isNotEmpty) {
        // Check for null and empty list for API response
        _orders = (ordersData['active'] as List)
            .map<Order>((item) => Order.fromJson(item))
            .toList();

        _orderHistory = (ordersData['history'] as List)
            .map<Order>((item) => Order.fromJson(item))
            .toList();

        debugPrint(
          'Fetched ${ordersData['active'].map((item) => Order.fromJson(item)).toList().length} current orders.',
        );
        debugPrint('Fetched ${_orderHistory.length} past orders.');
      } else if (ordersData != null && ordersData.isEmpty) {
        // Handle empty list case
        _orders = [];
        _orderHistory = [];
        _errorMessage = 'No orders found.';
      } else {
        // Handle null case
        _orders = [];
        _orderHistory = [];
        _errorMessage = 'Failed to load orders.';
      }
    } catch (e) {
      _errorMessage = 'Error fetching orders: $e';
      _orders = []; // Ensure orders list is empty on error
      _orderHistory = [];
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
