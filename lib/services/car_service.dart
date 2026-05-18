import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/car_model.dart';
import 'auth_service.dart';

class CarService {
  final AuthService _authService = AuthService();

  // Get all cars (public)
  Future<Map<String, dynamic>> getCars({
    int page = 1,
    int limit = 10,
    String? brand,
    String? transmission,
    bool? available,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (brand != null) params['brand'] = brand;
    if (transmission != null) params['transmission'] = transmission;
    if (available != null) params['available'] = available.toString();

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}')
        .replace(queryParameters: params);

    final headers = await _authService.getAuthHeaders();
    final response = await http.get(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Get single car
  Future<Map<String, dynamic>> getCar(String id) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authService.getAuthHeaders();
    final response = await http.get(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Check car availability
  Future<Map<String, dynamic>> checkAvailability(
    String id, {
    required String startDate,
    required String endDate,
  }) async {
    final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id/availability');
    final headers = await _authService.getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({'startDate': startDate, 'endDate': endDate}),
    );
    return jsonDecode(response.body);
  }

  // Create car (Admin)
  Future<Map<String, dynamic>> createCar(CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}');
    final headers = await _authService.getAuthHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(car.toJson()),
    );
    return jsonDecode(response.body);
  }

  // Update car (Admin)
  Future<Map<String, dynamic>> updateCar(String id, Map<String, dynamic> data) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authService.getAuthHeaders();
    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // Delete car (Admin)
  Future<Map<String, dynamic>> deleteCar(String id) async {
    final url =
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authService.getAuthHeaders();
    final response = await http.delete(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Parse cars list from API response
  List<CarModel> parseCars(Map<String, dynamic> response) {
    if (response['success'] == true && response['data'] != null) {
      final List data = response['data'] is List
          ? response['data']
          : (response['data']['cars'] ?? []);
      return data.map((json) => CarModel.fromJson(json)).toList();
    }
    return [];
  }
}
