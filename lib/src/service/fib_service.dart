import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment_request.dart';
import '../models/payment_status.dart';
import '../models/payment_response.dart';
import '../exceptions.dart';

class FibService {
  final String clientId;
  final String clientSecret;
  final String environment;
  String? _token;
  late final String _baseUrl;

  FibService({required this.clientId, required this.clientSecret, required this.environment}) {
    _baseUrl = _selectBaseUrl(environment);
  }

  String _selectBaseUrl(String env) {
    switch (env.toLowerCase()) {
      case 'prod':
      case 'production':
        return 'https://fib-prod.fib.iq';
      case 'stage':
      case 'staging':
        return 'https://fib-stage.fib.iq';
      case 'dev':
      case 'development':
      default:
        return 'https://fib-dev.fib.iq';
    }
  }

  Future<void> authenticate() async {
    final url = Uri.parse('$_baseUrl/auth/realms/fib-online-shop/protocol/openid-connect/token');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'grant_type': 'client_credentials',
        'client_id': clientId,
        'client_secret': clientSecret,
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['access_token'];
      if (_token == null) {
        throw FibAuthException('Access token missing from response');
      }
    } else {
      throw FibAuthException('Authentication failed: ${response.statusCode} ${response.body}');
    }
  }

  Future<PaymentResponse> createPayment(PaymentRequest request) async {
    if (_token == null) {
      throw FibAuthException('Not authenticated. Call authenticate() first.');
    }
    
    final url = Uri.parse('$_baseUrl/protected/v1/payments');
    final body = {
      "monetaryValue": {
        "amount": double.parse(request.amount),
        "currency": "IQD",
      },
      "statusCallbackUrl": request.statusCallbackUrl,
      "description": request.description,
      "redirectUri": request.redirectUri ?? "",
      "expiresIn": request.expiresIn ?? "PT8H6M12.345S",
      "refundableFor": request.refundableFor ?? "PT48H",
    };
    
    // Log request for debugging (remove in production)
    //print('Creating payment: ${body['monetaryValue']['amount']} ${body['monetaryValue']['currency']}');
    
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
      body: jsonEncode(body),
    );
    
    // Log response for debugging (remove in production)
    // print('Payment API response: ${response.statusCode}');
    
    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PaymentResponse.fromJson(data);
    } else {
      throw FibApiException('Create payment failed: ${response.statusCode} ${response.body}');
    }
  }

  Future<PaymentStatus> checkPaymentStatus(String paymentId) async {
    if (_token == null) {
      throw FibAuthException('Not authenticated. Call authenticate() first.');
    }
    final url = Uri.parse('$_baseUrl/protected/v1/payments/$paymentId/status');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PaymentStatus.fromJson(data);
    } else {
      throw FibApiException('Check payment status failed: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> cancelPayment(String paymentId) async {
    if (_token == null) {
      throw FibAuthException('Not authenticated. Call authenticate() first.');
    }
    final url = Uri.parse('$_baseUrl/protected/v1/payments/$paymentId/cancel');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
      body: jsonEncode({}),
    );
    if (response.statusCode == 204 || response.statusCode == 200) {
      return;
    } else {
      throw FibApiException('Cancel payment failed: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> refundPayment(String paymentId) async {
    if (_token == null) {
      throw FibAuthException('Not authenticated. Call authenticate() first.');
    }
    final url = Uri.parse('$_baseUrl/protected/v1/payments/$paymentId/refund');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
      body: jsonEncode({}),
    );
    if (response.statusCode == 202 || response.statusCode == 200) {
      return;
    } else {
      throw FibApiException('Refund payment failed: ${response.statusCode} ${response.body}');
    }
  }
}
