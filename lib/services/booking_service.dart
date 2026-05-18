import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/booking_model.dart';
import 'auth_service.dart';

class BookingService {
  final AuthService _authService = AuthService();

  // Get all bookings
  Future<Map<String, dynamic>> getBookings({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (status != null) params['status'] = status;

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}')
        .replace(queryParameters: params);
    final headers = await _authService.getAuthHeaders();
    final response = await http.get(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Get single booking
  Future<Map<String, dynamic>> getBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id');
    final headers = await _authService.getAuthHeaders();
    final response = await http.get(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Create booking — sekarang menerima pickupLocation & returnLocation yang WAJIB diisi API
  Future<Map<String, dynamic>> createBooking({
    required String carId,
    required String startDate,
    required String endDate,
    required String pickupLocation,   // WAJIB
    required String returnLocation,   // WAJIB
    String? notes,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authService.getAuthHeaders();
    final body = <String, dynamic>{
      'car': carId,
      'startDate': startDate,
      'endDate': endDate,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
    };
    if (notes != null && notes.isNotEmpty) body['notes'] = notes;

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }

  // Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/cancel');
    final headers = await _authService.getAuthHeaders();
    final response = await http.put(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Confirm booking (Admin)
  Future<Map<String, dynamic>> confirmBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/confirm');
    final headers = await _authService.getAuthHeaders();
    final response = await http.put(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Complete booking (Admin)
  Future<Map<String, dynamic>> completeBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/complete');
    final headers = await _authService.getAuthHeaders();
    final response = await http.put(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Parse bookings list from API response
  List<BookingModel> parseBookings(Map<String, dynamic> response) {
    if (response['success'] == true && response['data'] != null) {
      final List data = response['data'] is List
          ? response['data']
          : (response['data']['bookings'] ?? []);
      return data.map((json) => BookingModel.fromJson(json)).toList();
    }
    return [];
  }
}