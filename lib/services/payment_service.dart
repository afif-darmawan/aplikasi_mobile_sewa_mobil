import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/payment_model.dart';
import 'auth_service.dart';

class PaymentService {
  final AuthService _authService = AuthService();

  // Get all payments
  Future<Map<String, dynamic>> getPayments({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (status != null) params['status'] = status;

    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}',
    ).replace(queryParameters: params);
    final headers = await _authService.getAuthHeaders();
    final response = await http.get(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Get single payment
  Future<Map<String, dynamic>> getPayment(String id) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id',
    );
    final headers = await _authService.getAuthHeaders();
    final response = await http.get(url, headers: headers);
    return jsonDecode(response.body);
  }

  // Create payment — field names sesuai API docs
  Future<Map<String, dynamic>> createPayment({
    required String bookingId,
    required double amount,
    String method = 'transfer_bank',
    String? bankName,
    String? accountNumber,
    String? transactionId,
    String? proofOfPayment,
    String? notes,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await _authService.getAuthHeaders();

    // PERBAIKAN DI SINI
    final body = <String, dynamic>{
      'bookingId':
          bookingId, // Ubah 'booking' menjadi 'bookingId' sesuai dokumentasi API
      'amount': amount,
      'method': method,
    };

    if (bankName != null && bankName.isNotEmpty) {
      body['bankName'] = bankName;
    }
    if (accountNumber != null && accountNumber.isNotEmpty) {
      body['accountNumber'] = accountNumber;
    }
    if (transactionId != null && transactionId.isNotEmpty) {
      body['transactionId'] = transactionId;
    }
    if (proofOfPayment != null && proofOfPayment.isNotEmpty) {
      body['proofOfPayment'] = proofOfPayment;
    }
    if (notes != null && notes.isNotEmpty) {
      body['notes'] = notes;
    }

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }

  // Verify payment (Admin)
  Future<Map<String, dynamic>> verifyPayment(String id, {String? notes}) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id/verify',
    );
    final headers = await _authService.getAuthHeaders();
    final body = <String, dynamic>{};
    if (notes != null && notes.isNotEmpty) body['notes'] = notes;

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }

  // Refund payment (Admin)
  Future<Map<String, dynamic>> refundPayment(String id, {String? notes}) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id/refund',
    );
    final headers = await _authService.getAuthHeaders();
    final body = <String, dynamic>{};
    if (notes != null && notes.isNotEmpty) body['notes'] = notes;

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }

  // Parse payments list from API response
  List<PaymentModel> parsePayments(Map<String, dynamic> response) {
    if (response['success'] == true && response['data'] != null) {
      final List data = response['data'] is List
          ? response['data']
          : (response['data']['payments'] ?? []);
      return data.map((json) => PaymentModel.fromJson(json)).toList();
    }
    return [];
  }
}
