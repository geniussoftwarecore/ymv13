import '../entities/payment.dart';

abstract class PaymentRepository {
  Future<Payment> addPayment(PaymentRequest request);
}
