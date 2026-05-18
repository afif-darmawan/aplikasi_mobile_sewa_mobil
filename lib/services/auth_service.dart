import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';

  // Register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/register');
    final body = {
      'name': name,
      'email': email,
      'password': password,
    };
    if (phone != null && phone.isNotEmpty) body['phone'] = phone;
    if (address != null && address.isNotEmpty) body['address'] = address;

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (data['success'] == true) {
        await _saveTokens(data);
        await _saveUser(data);
      }
    }
    return data;
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (data['success'] == true) {
        await _saveTokens(data);
        await _saveUser(data);
      }
    }
    return data;
  }

  // Get current user profile
  Future<Map<String, dynamic>> getMe() async {
    final token = await getToken();
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/me');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return jsonDecode(response.body);
  }

  // Logout
  Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        final url =
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/logout');
        await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (_) {}
    await clearAll();
  }

  // Save tokens from response
  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    // API returns accessToken in data.data.accessToken
    String? token = data['token'] ?? data['accessToken'];
    if (token == null && data['data'] is Map) {
      token = data['data']['token'] ?? data['data']['accessToken'];
    }
    if (token != null) {
      await prefs.setString(_tokenKey, token);
    }

    String? refreshToken = data['refreshToken'];
    if (refreshToken == null && data['data'] is Map) {
      refreshToken = data['data']['refreshToken'];
    }
    if (refreshToken != null) {
      await prefs.setString(_refreshTokenKey, refreshToken);
    }
  }

  // Save user data
  Future<void> _saveUser(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? userData;
    if (data['data'] is Map && data['data']['user'] is Map) {
      userData = Map<String, dynamic>.from(data['data']['user']);
    } else if (data['user'] is Map) {
      userData = Map<String, dynamic>.from(data['user']);
    } else if (data['data'] is Map) {
      userData = Map<String, dynamic>.from(data['data']);
    }
    if (userData != null) {
      await prefs.setString(_userKey, jsonEncode(userData));
    }
  }

  // Get saved token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Get saved user
  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(_userKey);
    if (userStr != null) {
      return UserModel.fromJson(jsonDecode(userStr));
    }
    return null;
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Clear all stored data
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
  }

  // Get auth headers
  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}
