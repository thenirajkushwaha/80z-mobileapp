import 'package:canteenapp/data_models/slot_model.dart';
import 'package:canteenapp/services/payment_service.dart';
import 'package:flutter/material.dart';

import 'package:canteenapp/providers/auth_provider.dart';
import 'package:canteenapp/providers/food_provider.dart';
import 'package:provider/provider.dart';

import 'package:canteenapp/data_models/cart_model.dart';
import 'package:canteenapp/data_models/food_model.dart';
import 'package:canteenapp/data_models/quote_cart.dart';

import 'package:canteenapp/services/api_service.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CartProvider extends ChangeNotifier {
  late AuthProvider _authProvider;
  late FoodProvider _foodProvider;

  List<CartItem> _userCartItems = [];
  List<Food> _foodItems = [];

  // CartProvider(AuthProvider auth, FoodProvider food) {
  //   _authProvider = auth;
  //   _foodProvider = food;
  //   _foodItems = _foodProvider.foodItems;
  // }

  /// Called by ProxyProvider.update to refresh dependencies without losing state
  void update(AuthProvider auth, FoodProvider food) {
    _authProvider = auth;
    _foodProvider = food;
    _foodItems = _foodProvider.foodItems;
  }

  bool _isCartLoading = false;
  bool _isUpdatingCart = false;
  String? _errorMessage;

  double base_price = 0.0;
  double charge_price = 0.0;
  double orderRela_charge = 0.0;

  bool _isOverLimit = false;
  bool get isOverLimit => _isOverLimit;

  String? _orderNote = "";
  String? get orderNote => _orderNote;
  void setOrderNote(String val) {
    _orderNote = val;
  }

  List<Slot> _slots = [];
  List<Slot> get slots => _slots;

  String? _orderMode = "dineIn";
  String? get orderMode => _orderMode;
  void setOrderMode(String val) {
    _orderMode = val;
  }

  int _selectedSlotId = -1;
  int _prevSlot = 0;
  int get selectedSlotId => _selectedSlotId;
  void setSelectedSlotId(int val) {
    _prevSlot = _selectedSlotId;
    _selectedSlotId = val;
    quoteCart();
  }

  int? getSlotIdByName(String slotName) {
    for (final s in _slots) {
      if (s.name == slotName.toUpperCase()) return s.id;
    }
    return null;
  }

  List<Food> get foodItems => _foodItems;

  List<CartItem> get userCartItems => _userCartItems;
  bool get isCartLoading => _isCartLoading;
  bool get isUpdatingCart => _isUpdatingCart;
  String? get errorMessage => _errorMessage;

  double get basePrice => base_price;
  double get chargePrice => charge_price;
  double get orderRelaCharge => orderRela_charge;

  double get totalPrice => base_price + charge_price + orderRelaCharge;

  double? get currentSlotLimit {
    if (_selectedSlotId == -1) {
      return double.infinity;
    } // No slot selected → No limit
    final slot = _slots.firstWhere(
      (s) => s.id == _selectedSlotId,
      orElse: () => Slot(
        id: -1,
        name: '',
        canteenName: '',
        deliveryTime: '',
        maxOrderLimit: double.infinity,
        slotType: '',
      ),
    );
    return slot.maxOrderLimit == 0 ? null : slot.maxOrderLimit;
  }

  /// Clears any error messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Validates cart update parameters
  bool _validateCartUpdateParams({
    required int foodId,
    int? quantity,
    int? quantityChange,
  }) {
    if (foodId == -1) {
      _errorMessage = 'Food ID cannot be empty';
      return false;
    }

    if (quantity == null && quantityChange == null) {
      _errorMessage = 'Either quantity or quantityChange must be provided';
      return false;
    }

    if (quantity != null && quantity < 0) {
      _errorMessage = 'Quantity cannot be negative';
      return false;
    }

    return true;
  }

  /// Updates a single cart item in the local state
  void _updateLocalCartItem(
    int foodId,
    int newQuantity,
    String? cartItemId,
  ) async {
    // Validate newQuantity
    if (newQuantity < 0) {
      _errorMessage = 'Quantity cannot be negative';
      return;
    }

    final existingIndex = _userCartItems.indexWhere(
      (item) => item.foodId == foodId,
    );

    if (newQuantity <= 0) {
      // Remove item if quantity is 0 or negative
      if (existingIndex != -1) {
        _userCartItems.removeAt(existingIndex);
      }
    } else {
      // Update existing item or add new one
      if (existingIndex != -1) {
        _userCartItems[existingIndex] = _userCartItems[existingIndex].copyWith(
          quantity: newQuantity,
        );
      } else {
        _userCartItems.add(
          CartItem(
            id: cartItemId ?? DateTime.now().millisecondsSinceEpoch.toString(),
            foodId: foodId,
            quantity: newQuantity,
          ),
        );
      }
    }
  }

  void _storeCart() async {
    final prefs = await SharedPreferences.getInstance();
    if (_userCartItems.isNotEmpty) {
      await prefs.setString(
        'cart',
        jsonEncode(_userCartItems.map((item) => item.toJson()).toList()),
      );
    } else {
      await prefs.remove('cart'); // Clear cart if empty
    }
  }

  /// Handles different types of errors
  void _handleError(dynamic error) {
    if (error is ArgumentError) {
      _errorMessage = error.message;
    } else if (error.toString().contains('NetworkException')) {
      _errorMessage = 'Network error. Please check your connection.';
    } else if (error.toString().contains('401')) {
      _errorMessage = 'Authentication failed. Please log in again.';
    } else if (error.toString().contains('404')) {
      _errorMessage = 'Food item not found.';
    } else if (error.toString().contains('400')) {
      _errorMessage = 'Invalid request. Please check your input.';
    } else {
      _errorMessage = 'An unexpected error occurred: $error';
    }
  }

  Future<void> fetchSlots() async {
    // _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedSlots = await PaymentService.fetchSlots(
        _authProvider.accessToken,
        _authProvider.user!.hostel!.id,
      );
      _slots = fetchedSlots;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      // _isLoading = false;
      notifyListeners();
    }
  }

  bool slotTypeExists(String type) {
    return _slots.any(
      (slot) => slot.slotType.toUpperCase() == type.toUpperCase(),
    );
  }

  void handleSlotSwitch(int newSlotId, BuildContext context) {
    _selectedSlotId = newSlotId;

    if (newSlotId == -1) {
      _isOverLimit = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    final double total = base_price;

    if (total > currentSlotLimit!) {
      _isOverLimit = true;
      _errorMessage = "Cart exceeds ₹$currentSlotLimit. Reduce quantity.";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage!),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      _isOverLimit = false;
      _errorMessage = null;
    }

    notifyListeners();
  }

  bool _isFree = false;
  bool get isFree => _isFree;
  bool _isAppChargeFree = true;
  bool get isAppChargeFree => _isAppChargeFree;

  QuotedCart? _quotedCart;
  QuotedCart? get quotedCart => _quotedCart;

  Future<QuotedCart?> quoteCart() async {
    try {
      final response = await PaymentService.quoteCart(
        _authProvider.accessToken,
        _userCartItems,
        _orderMode,
        _foodProvider.foodItems.first.canteenId,
        _selectedSlotId,
        _authProvider.user!.hostel!.id,
      );

      if (response["missing"] == true) {
        for (var item in response["items"]) {
          _userCartItems.removeWhere((cartItem) => cartItem.foodId == item);
        }
        _storeCart();
        _foodProvider.fetchFoodData();
        notifyListeners();
        return null;
      }

      final cart = QuotedCart.fromJson(response);
      _quotedCart = cart; // store in provider

      notifyListeners();
      return cart;
    } catch (e) {
      _errorMessage = 'Error fetching cart: $e';
      print(_errorMessage);
      notifyListeners();
      return null;
    }
  }

  // New method to fetch the user's entire cart
  Future<void> fetchUserCart(BuildContext context) async {
    _isCartLoading = true;
    _errorMessage = null; // Clear general error message
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      String? cartJson = prefs.getString('cart');
      _foodItems = Provider.of<FoodProvider>(context, listen: false).foodItems;

      if (cartJson != null && cartJson.isNotEmpty) {
        try {
          final cartDataRaw = jsonDecode(cartJson) as List<dynamic>;
          _userCartItems = cartDataRaw
              .where(
                (item) => _foodItems.any(
                  (foodItem) => foodItem.id == item['food_id'],
                ),
              )
              .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
              .toList();
        } catch (parseError) {
          // If cart data is corrupted, clear it and start fresh
          print('Cart data corrupted, clearing cart: $parseError');
          _userCartItems = [];
          await prefs.remove('cart');
        }
      } else {
        // Initialize empty cart - this is normal, not an error
        _userCartItems = [];
      }

      quoteCart();
      fetchSlots();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error fetching cart data: $e';
      print('Provider Error: $_errorMessage'); // Log for debugging
    } finally {
      _isCartLoading = false;
      notifyListeners();
    }
  }

  // Responsible for all the changes made to the cart
  Future<bool> updateCart({
    required int foodId,
    int? quantity,
    int? quantityChange,
    BuildContext? context, // Added for showing feedback
  }) async {
    if (!_validateCartUpdateParams(
      foodId: foodId,
      quantity: quantity,
      quantityChange: quantityChange,
    )) {
      notifyListeners();
      return false;
    }

    _isUpdatingCart = true;
    _errorMessage = null;
    notifyListeners();

    try {
      int newQuantity;
      if (quantity != null) {
        newQuantity = quantity;
      } else if (quantityChange != null) {
        final currentQuantity = getItemQuantity(foodId);
        newQuantity = currentQuantity + quantityChange;
      } else {
        _errorMessage = 'Either quantity or quantityChange must be provided';
        _isUpdatingCart = false;
        notifyListeners();
        return false;
      }

      // --- Create temporary cart copy for projected price ---
      final tempCart = List<CartItem>.from(_userCartItems);
      final existingIndex = tempCart.indexWhere((i) => i.foodId == foodId);

      if (newQuantity <= 0 && existingIndex != -1) {
        tempCart.removeAt(existingIndex);
      } else if (existingIndex != -1) {
        tempCart[existingIndex] = tempCart[existingIndex].copyWith(
          quantity: newQuantity,
        );
      } else if (newQuantity > 0) {
        tempCart.add(
          CartItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            foodId: foodId,
            quantity: newQuantity,
          ),
        );
      }

      // --- Calculate total projected cost ---
      final newBasePrice = _calculateBasePrice(tempCart);
      final limit = currentSlotLimit;

      // --- Enforce slot price limit ---
      // --- Soft slot limit check (warn only, don't block) ---
      if (limit != null && newBasePrice > limit) {
        _isOverLimit = true;

        // if (context != null) {
        //   ScaffoldMessenger.of(context).showSnackBar(
        //     SnackBar(
        //       content: const Text("Cart exceeds limit. Reduce quantity."),
        //       behavior: SnackBarBehavior.floating,
        //       duration: Duration(seconds: 2),
        //     ),
        //   );
        // }
      } else {
        _isOverLimit = false;
      }

      // --- Apply cart update ---
      _updateLocalCartItem(foodId, newQuantity, null);
      _storeCart();
      quoteCart();
      notifyListeners();

      _isUpdatingCart = false;
      return true;
    } catch (e) {
      _handleError(e);
      _isUpdatingCart = false;
      notifyListeners();
      return false;
    }
  }

  double _calculateBasePrice(List<CartItem> items) {
    double total = 0;
    for (var item in items) {
      final food = _foodItems.firstWhere(
        (f) => f.id == item.foodId,
        orElse: () => Food(
          id: -1,
          name: '',
          price: 0,
          canteenId: -1,
          ownerId: -1,
          category: '',
          available: false,
          stockCount: 0,
          prepTime: 0,
          isMrpFixed: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      total += food.price * item.quantity;
    }
    return total;
  }

  /// Updates multiple cart items efficiently
  Future<bool> updateMultipleCartItems(
    List<Map<String, dynamic>> updates,
  ) async {
    if (updates.isEmpty) return true;

    _isUpdatingCart = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool allSuccess = true;
      List<String> errors = [];

      // Process updates sequentially to maintain order
      for (final update in updates) {
        try {
          _updateLocalCartItem(update['foodId'], update['quantity']!, null);
          notifyListeners();
        } catch (e) {
          allSuccess = false;
          errors.add('Error updating ${update['foodId']}: $e');
        }
      }

      _storeCart();
      quoteCart();
      if (!allSuccess) {
        _errorMessage = 'Some items failed to update: ${errors.join(', ')}';
      }

      _isUpdatingCart = false;
      notifyListeners();
      return allSuccess;
    } catch (e) {
      _handleError(e);
      _isUpdatingCart = false;
      notifyListeners();
      return false;
    }
  }

  /// Resets the count of all food items in the cart to 0 efficiently
  Future<bool> emptyCart() async {
    if (_userCartItems.isEmpty) return true;

    final updates = _userCartItems
        .map((item) => {'foodId': item.foodId, 'quantity': 0})
        .toList();

    return await updateMultipleCartItems(updates);
  }

  /// Gets the total quantity of items in the cart
  int get totalItems {
    return _userCartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Checks if a specific food item is in the cart
  bool isInCart(String foodId) {
    return _userCartItems.any((item) => item.foodId == foodId);
  }

  /// Gets the quantity of a specific food item in the cart
  int getItemQuantity(int foodId) {
    final item = _userCartItems.firstWhere(
      (item) => item.foodId == foodId,
      orElse: () => CartItem(id: '', foodId: foodId, quantity: 0),
    );
    return item.quantity;
  }
}
