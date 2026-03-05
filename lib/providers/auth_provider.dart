import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canteenapp/services/api_service.dart';
import 'package:canteenapp/data_models/user_model.dart';
import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart'; // Add this package to pubspec.yaml

class AuthProvider with ChangeNotifier {
  String? _accessToken;
  String? _refreshToken;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  User? _user;
  String? _userEmail; // Temporarily store email during OTP flow

  // Placeholder lists; assuming these will be populated from API later
  List<UserCollege> _colleges = [];
  List<Hostel> _canteens = [];

  String ad_path = '';

  String? fcm_token = '';

  final ApiService _apiService = ApiService();

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  List<UserCollege> get colleges => _colleges;
  List<Hostel> get canteens => _canteens;
  User? get user => _user;
  String? get userEmail => _userEmail;

  // Convenience getter for user ID
  String? get userId => _user?.id;

  String? get adPath => ad_path;

  String? get fcmToken => fcm_token;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    await _loadAuth();
    if (_isAuthenticated) {
      await fetchUser();
      // Fetch hostels based on user's college if user is logged in
      await fetchColleges();
      if (_user != null && _user!.college != null) {
        await fetchCanteens(collegeId: _user!.college!.id);
      }
    }
    await fetchAd();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Checks if the access token is expired or about to expire soon.
  bool _isAccessTokenExpiredOrNearExpiry() {
    if (_accessToken == null || _accessToken!.isEmpty) return true;

    try {
      final decodedToken = JwtDecoder.decode(_accessToken!);
      if (decodedToken == null || !decodedToken.containsKey('exp')) {
        print('Invalid token format: missing expiry');
        return true;
      }

      final expiryTimestamp = decodedToken['exp'] as int;
      final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final timeUntilExpiry = expiryTimestamp - currentTime;

      // Consider token expired if within 5 minutes of actual expiry
      return timeUntilExpiry < 300;
    } catch (e) {
      print('Error decoding access token: $e');
      return true; // Assume expired if decoding fails
    }
  }

  Future<void> fetchAd() async {
    ad_path = await _apiService.fetchAd(accessToken);
    notifyListeners();
  }

  void saveFCM(String? fcmToken) {
    fcm_token = fcmToken;
    updateFCMToken();
  }

  Future<void> updateFCMToken() async {
    await _apiService.storeToken(accessToken, fcm_token);
  }

  /// Loads the authentication tokens and user from local storage.
  Future<void> _loadAuth() async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      final prefs = await SharedPreferences.getInstance();
      _accessToken = prefs.getString('access_token');
      _refreshToken = prefs.getString('refresh_token');
      final userJson = prefs.getString('user');

      if (userJson != null) {
        try {
          _user = User.fromJson(jsonDecode(userJson));
        } catch (e) {
          print('Error parsing stored user data: $e');
          // Clear invalid user data
          await prefs.remove('user');
          _user = null;
        }
      }

      _isAuthenticated =
          _accessToken != null &&
          _refreshToken != null &&
          _accessToken!.isNotEmpty &&
          _refreshToken!.isNotEmpty;

      if (_isAuthenticated) {
        print('User loaded from preferences. Authenticated: $_isAuthenticated');
        // Check token expiry and refresh if needed
        if (_isAccessTokenExpiredOrNearExpiry()) {
          print('Access token expired or near expiry, attempting refresh...');
          final refreshSuccess = await _refreshAccessToken();
          if (!refreshSuccess) {
            print('Token refresh failed, user will need to re-authenticate');
          }
        }
      } else {
        print('No valid tokens found in preferences');
      }
    } catch (e) {
      _setErrorMessage('Failed to load authentication data: $e');
      _isAuthenticated = false;
      print('Error loading auth data: $e');
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Stores the authentication tokens and user in local storage.
  Future<void> _saveAuthTokens(
    String accessToken,
    String refreshToken,
    User? user,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', accessToken);
    await prefs.setString('refresh_token', refreshToken);
    if (user != null) {
      await prefs.setString('user', jsonEncode(user.toJson()));
    } else {
      await prefs.remove('user'); // Clear user if null is passed
    }
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _user = user;
    _isAuthenticated = _accessToken != null && _refreshToken != null;
    notifyListeners();
  }

  /// Removes the authentication tokens and user from local storage.
  Future<void> _removeAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('user');
    _accessToken = null;
    _refreshToken = null;
    _isAuthenticated = false;
    _user = null;
    _userEmail = null; // Clear temporary email on logout
    notifyListeners();
  }

  /// Step 1: Checks if a user exists and requests the appropriate OTP.
  /// Returns a map with 'success' and 'isNewUser'.
  Future<Map<String, dynamic>> requestOTP(String email) async {
    _setLoading(true);
    _setErrorMessage(null);
    _userEmail = email;

    try {
      final OTPsent = await _apiService.requestOTP(email);
      if (OTPsent!['success']) {
        return {'success': true};
      } else {
        _setErrorMessage(OTPsent['message']);
        return {
          'success': false,
          'message': OTPsent['message'].toString().toLowerCase(),
        };
      }
    } catch (e) {
      _setErrorMessage('Network error during OTP request: $e');
      return {'success': false, 'message': 'network error'};
    } finally {
      _setLoading(false);
    }
  }

  /// Step 2: Verifies the OTP and proceeds based on whether it's a new or existing user.
  /// Returns a map with 'success' and 'new_user' status.
  Future<Map<String, dynamic>> verifyOtpAndProceed(String otp) async {
    _setLoading(true);
    _setErrorMessage(null);

    if (_userEmail == null) {
      _setErrorMessage('No email provided for OTP verification.');
      _setLoading(false);
      return {'success': false, 'new_user': false};
    }

    try {
      final Map<String, dynamic>? verificationData = await _apiService
          .verifyOTP(_userEmail!, otp);

      if (!verificationData!["new_user"]) {
        // Existing user: Verify login OTP
        // final loginData = await _apiService.login(_userEmail!, otp);
        if (verificationData != null &&
            verificationData.containsKey('access') &&
            verificationData.containsKey('refresh')) {
          await _saveAuthTokens(
            verificationData['access']!,
            verificationData['refresh']!,
            null, // User details will  fetched immediately after this
          );
          // Fetch and save user details after successful login
          final userStatus = await fetchUser();
          if (!userStatus) {
            // Handle case where user details couldn't be fetched post-login
            print('Warning: User logged in but details could not be fetched.');
            // You might choose to log out or leave user in a partially authenticated state
          }
          return {'success': true, 'new_user': false};
        } else {
          _setErrorMessage('Login failed. Invalid OTP or server error.');
          return {'success': false, 'new_user': false};
        }
      } else {
        // New user: Verify signup OTP
        if (verificationData != null && verificationData['new_user'] == true) {
          _accessToken = verificationData['access'];
          return {'success': true, 'new_user': true};
        } else {
          _setErrorMessage('OTP verification failed. Please try again.');
          return {'success': false, 'new_user': false};
        }
      }
    } catch (e) {
      _setErrorMessage('Network error during OTP verification: $e');
      return {'success': false, 'new_user': false};
    } finally {
      _setLoading(false);
    }
  }

  /// Step 3 (for new users): Completes the registration process.
  /// Returns true on successful registration and login, false otherwise.
  Future<bool> signup({
    required String name,
    required String mobile,
    required DateTime? dob,
    required String? gender,
    required int collegeId,
    required int hostelId,
  }) async {
    _setLoading(true);
    _setErrorMessage(null);

    try {
      final result = await _apiService.signup(
        email: _userEmail!,
        name: name,
        mobile: mobile,
        dob: dob,
        gender: gender,
        collegeId: collegeId,
        hostelId: hostelId,
      );

      if (result != null &&
          result.containsKey('access') &&
          result.containsKey('refresh') &&
          result.containsKey('user_id') && // Expecting user_id
          result.containsKey('student_id')) {
        // Expecting username
        // if (_accessToken != result['access']) return false;

        // Construct User model from signup response
        final newUser = User(
          id: result['user_id'].toString(),
          username: result['student_id'].toString(),
          email: _userEmail!, // Use the stored email
          name: name,
          mobile: mobile,
          dob: dob != null ? dob
              .toIso8601String()
              .split('T')
              .first : '', // Ensure format matches backend
          gender: gender,
          college: colleges.firstWhere(
            (c) => c.id == collegeId,
          ), // Create a basic UserCollege
          hostel: canteens.firstWhere((h) => h.id == hostelId),
        );

        await _saveAuthTokens(
          result['access']!,
          result['refresh']!,
          newUser, // Save the new user object
        );
        return true;
      } else {
        _setErrorMessage(
          'Registration completion failed. Invalid response from server.',
        );
        return false;
      }
    } catch (e) {
      _setErrorMessage('Network error during registration completion: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Fetches the user details from the backend and updates the [_user] object.
  Future<bool> fetchUser() async {
    if (_accessToken == null) {
      _setErrorMessage('No access token available to fetch user details.');
      return false;
    }
    _setLoading(true);
    _setErrorMessage(null);
    try {
      final fetchedUser = await _apiService.getUserDetails(_accessToken!);
      if (fetchedUser != null) {
        _user = fetchedUser;

        // Also update the stored user details
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(_user!.toJson()));

        notifyListeners();
        return true;
      } else {
        _setErrorMessage(
          'Failed to fetch user details. Token might be invalid.',
        );
        return false;
      }
    } catch (e) {
      _setErrorMessage('Network error fetching user details: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Attempts to refresh the access token using the refresh token.
  /// Returns true if successful, false otherwise.
  Future<bool> _refreshAccessToken() async {
    if (_refreshToken == null) {
      print('No refresh token available to refresh.');
      _setErrorMessage('Session expired. Please log in again.');
      await logout();
      return false;
    }
    _setLoading(true);
    _setErrorMessage(null);
    try {
      final tokens = await _apiService.refreshToken(_refreshToken!);
      if (tokens != null &&
          tokens.containsKey('access_token') &&
          tokens.containsKey('refresh_token')) {
        await _saveAuthTokens(
          tokens['access_token']!,
          tokens['refresh_token']!,
          _user,
        );
        print('Access token refreshed successfully.');
        
        return true;
      } else {
        _setErrorMessage('Failed to refresh token. Please log in again.');
        await logout(); // Logout if refresh fails (e.g., refresh token expired)
        return false;
      }
    } catch (e) {
      _setErrorMessage('Network error refreshing token: $e');
      await logout(); // Logout on network error during refresh
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates user details on the backend.
  Future<void> updateUser(User user) async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      if (_accessToken == null) {
        _setErrorMessage('Not authenticated. Please log in.');
        return;
      }
      // Ensure token is valid before making the request
      if (_isAccessTokenExpiredOrNearExpiry()) {
        final refreshed = await _refreshAccessToken();
        if (!refreshed) {
          _setErrorMessage('Failed to refresh token before updating user.');
          return; // Stop if refresh fails
        }
      }

      final success = await _apiService.updateUser(
        user: user,
        authToken: _accessToken!,
      );
      if (success == true) {
        _user = user; // Update local user state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'user',
          jsonEncode(user.toJson()),
        ); // Save updated user to prefs

        notifyListeners();
        print('User details updated successfully locally and on backend.');
      } else {
        _setErrorMessage('Failed to update user details.');
      }
    } catch (e) {
      _setErrorMessage('Network error: Could not update user.');
    } finally {
      _setLoading(false);
    }
  }

  /// Logs out the current user.
  Future<void> logout() async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      if (_accessToken != null) {
        // Optionally call backend logout endpoint, though often not strictly necessary
        // with JWTs if tokens are client-side only. If backend tracks sessions, it's good.
        await _apiService.logout(_accessToken!, _refreshToken!);
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('cart');
      }
      await _removeAuth(); // Clear local storage
      notifyListeners();
      print('User logged out successfully.');
    } catch (e) {
      _setErrorMessage('Error logging out: $e');
      print('User logged out unsuccessfully.');

    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteAccount(String? reason) async {
    final status = await _apiService.deleteAccount(accessToken, reason);

    if (status) {
      logout();
    }
  }

  // --- Utility/Helper methods for UI ---

  /// Fetches colleges from the API.
  Future<void> fetchColleges() async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      // Ensure token is valid before making the request
      final List<UserCollege>? fetched = await _apiService
          .fetchColleges(); // Assuming this API exists
      if (fetched != null) {
        _colleges = fetched;
        notifyListeners();
      } else {
        _setErrorMessage('Failed to fetch colleges.');
      }
    } catch (e) {
      _setErrorMessage('Network error fetching colleges: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Fetches canteens from the API.
  Future<void> fetchCanteens({int? collegeId}) async {
    _setLoading(true);
    _setErrorMessage(null);
    try {
      final List<Hostel>? fetched = await _apiService.fetchHostel(
        collegeId: collegeId, // Pass canteen ID if available
      ); // Assuming this API exists
      if (fetched != null) {
        _canteens = fetched;
        notifyListeners();
      } else {
        _setErrorMessage('Failed to fetch canteens.');
      }
    } catch (e) {
      _setErrorMessage('Network error fetching canteens: $e');
    } finally {
      _setLoading(false);
    }
  }
}
