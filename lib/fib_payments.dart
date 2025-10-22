import 'src/models/payment_request.dart';
import 'src/models/payment_status.dart';
import 'src/models/payment_response.dart';
import 'src/service/fib_service.dart';

// Re-export for external consumers
export 'src/models/payment_request.dart';
export 'src/models/payment_status.dart';
export 'src/models/payment_response.dart';

class FibPayments {
  final String clientId;
  final String clientSecret;
  final String environment;
  late FibService _service;

  FibPayments({required this.clientId, required this.clientSecret, required this.environment}) {
    _service = FibService(clientId: clientId, clientSecret: clientSecret, environment: environment);
  }

  Future<void> authenticate() => _service.authenticate();
  Future<PaymentResponse> createPayment(PaymentRequest request) => _service.createPayment(request);
  Future<PaymentStatus> checkPaymentStatus(String paymentId) => _service.checkPaymentStatus(paymentId);
  Future<void> cancelPayment(String paymentId) => _service.cancelPayment(paymentId);
  Future<void> refundPayment(String paymentId) => _service.refundPayment(paymentId);
}
