import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  // 🔗 Your Flask backend base URL
  static String get baseUrl {
    // FORCE HARDCODED IP FOR PHONE TESTING TO BYPASS ANY CACHE ISSUES
    print('🚀 FORCING IP: http://192.168.1.24:5000');
    return 'http://192.168.1.24:5000';
  }
  // ─────────────────────────────────────────────
  // HEADERS
  // ─────────────────────────────────────────────

  static Future<Map<String, String>> _getHeaders({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ─────────────────────────────────────────────
  // AUTH APIs
  // ─────────────────────────────────────────────

  /// Login with email and password
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: await _getHeaders(),
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Save real token locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['token']);
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Invalid email or password'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Login via OAuth provider (Keycloak, Auth0, Google, etc.)
  static Future<Map<String, dynamic>> loginWithOAuth({String? role}) async {
    try {
      final String webClientId = dotenv.env['OAUTH_CLIENT_ID'] ?? '';

      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(
        clientId: webClientId.isNotEmpty ? webClientId : null,
        serverClientId: webClientId.isNotEmpty ? webClientId : null,
      );

      GoogleSignInAccount? userAccount;
      try {
        userAccount = await googleSignIn.authenticate(
          scopeHint: ['email', 'profile', 'openid'],
        );
        if (userAccount == null) {
          return {'success': false, 'message': 'Sign in canceled by user'};
        }
      } catch (e) {
        return {'success': false, 'message': 'Sign in error: ${e.toString()}'};
      }

      final GoogleSignInAuthentication authInfo = await userAccount.authentication;
      if (authInfo.idToken != null) {
        // Send the ID token and optional role to Flask backend
        final bodyData = {'id_token': authInfo.idToken};
        if (role != null) bodyData['role'] = role;

        final response = await http
            .post(
              Uri.parse('$baseUrl/auth/oauth'),
              headers: await _getHeaders(),
              body: jsonEncode(bodyData),
            )
            .timeout(const Duration(seconds: 15));

        final data = jsonDecode(response.body);

        if (response.statusCode == 200 || response.statusCode == 201) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', data['token']);
          return {'success': true, 'data': data['data']};
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'OAuth authentication failed on server'
          };
        }
      }
      return {'success': false, 'message': 'Failed to retrieve Google Identity token'};
    } catch (e) {
      return {'success': false, 'message': 'OAuth error: ${e.toString()}'};
    }
  }

  /// Register a new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    String role = 'buyer', // 'buyer' or 'seller'
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: await _getHeaders(),
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'phone': phone,
              'role': role,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Logout — clears local token
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Get saved token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // ─────────────────────────────────────────────
  // PRODUCTS APIs
  // ─────────────────────────────────────────────

  /// Get all products
  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: await _getHeaders(auth: true),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch products'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Update single product price (Admin only)
  static Future<Map<String, dynamic>> updateProductPrice(String productId, double newPrice) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/admin/products/$productId/price'),
            headers: await _getHeaders(auth: true),
            body: jsonEncode({'price': newPrice}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update price'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get single product by ID
  static Future<Map<String, dynamic>> getProductById(String productId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products/$productId'),
            headers: await _getHeaders(auth: true),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Product not found'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ─────────────────────────────────────────────
  // ORDERS APIs
  // ─────────────────────────────────────────────

  /// Place a new bulk cart order
  static Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/orders'),
            headers: await _getHeaders(auth: true),
            body: jsonEncode(orderData),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Order placement failed'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get all orders for the logged-in buyer
  static Future<Map<String, dynamic>> getMyOrders() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/orders/my'),
            headers: await _getHeaders(auth: true),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch orders'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ─────────────────────────────────────────────
  // ADMIN APIs
  // ─────────────────────────────────────────────

  /// Get all orders (Admin only)
  static Future<Map<String, dynamic>> getAllOrders() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/admin/orders'),
            headers: await _getHeaders(auth: true),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch all orders'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Update order status (Admin only)
  static Future<Map<String, dynamic>> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/admin/orders/$orderId/status'),
            headers: await _getHeaders(auth: true),
            body: jsonEncode({'status': newStatus}),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update status'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ─────────────────────────────────────────────
  // USER / PROFILE APIs
  // ─────────────────────────────────────────────

  /// Get current user profile
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/profile'),
            headers: await _getHeaders(auth: true),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch profile'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // ─────────────────────────────────────────────
  // VERIFICATION
  // ─────────────────────────────────────────────

  /// Check verification status
  static Future<Map<String, dynamic>> checkVerification() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/verify/status'),
            headers: await _getHeaders(auth: true),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Verification check failed'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}