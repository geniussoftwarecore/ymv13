import '../entities/payment.dart';

abstract class PaymentHistoryRepository {
  Future<List<Payment>> getPaymentHistory(String invoiceId);
}
