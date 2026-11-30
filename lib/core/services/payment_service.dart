import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/payment_config.dart';
import '../utils/logger.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ChapaService {
  // For Web (Edge), direct requests to Chapa are blocked by CORS.
  // In a production environment, this should go through your Node.js backend.
  // For local debugging, we use a proxy or informative error handling.
  
  final String _secretKey = PaymentConfig.chapaSecretKey;
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> initializePayment({
    required double amount,
    required String currency,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
    String? callbackUrl,
    String? returnUrl,
  }) async {
    try {
      AppLogger.i('Initializing Chapa payment: amount=$amount, txRef=$txRef');
      
      final String targetUrl = 'https://api.chapa.co/v1/transaction/initialize';
      final String finalUrl = kIsWeb 
          ? 'https://corsproxy.io/?${Uri.encodeComponent(targetUrl)}' 
          : targetUrl;

      final response = await http.post(
        Uri.parse(finalUrl),
        headers: {
          'Authorization': 'Bearer $_secretKey',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'amount': amount.toString(),
          'currency': currency,
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'tx_ref': txRef,
          'callback_url': callbackUrl ?? PaymentConfig.callbackUrl,
          'return_url': returnUrl ?? PaymentConfig.returnUrl,
          'customization': {
            'title': 'ServiceBook',
            'description': 'Payment for medical orders',
            'logo': PaymentConfig.servicebookLogo,
          },
        }),
      );

      AppLogger.i('Chapa response status: ${response.statusCode}');

      if (response.body.isEmpty) {
        throw Exception('Empty response from payment gateway.');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      
      if (response.statusCode == 200 || (data['status'] == 'success')) {
        AppLogger.i('Chapa initialization success');
        return data['data'];
      } else {
        final errorMessage = data['message'] ?? 'Payment initialization failed (Status: ${response.statusCode})';
        AppLogger.e('Chapa initialization failed: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      AppLogger.e('Error initializing Chapa payment: $e');
      rethrow;
    }
  }

  Future<bool> verifyPayment(String txRef) async {
    try {
      AppLogger.i('Verifying Chapa payment: txRef=$txRef');
      
      final String targetUrl = 'https://api.chapa.co/v1/transaction/verify/$txRef';
      final String finalUrl = kIsWeb 
          ? 'https://corsproxy.io/?${Uri.encodeComponent(targetUrl)}' 
          : targetUrl;

      final response = await http.get(
        Uri.parse(finalUrl),
        headers: {
          'Authorization': 'Bearer $_secretKey',
          'Accept': 'application/json',
        },
      );

      if (response.body.isEmpty) return false;
      final Map<String, dynamic> data = jsonDecode(response.body);

      if ((response.statusCode == 200 || data['status'] == 'success') && data['data']?['status'] == 'success') {
        AppLogger.i('Chapa payment verified successfully');
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.e('Error verifying Chapa payment: $e');
      return false;
    }
  }
}
