import '../entities/payment.dart';
import '../repositories/payment_history_repository.dart';

class GetPaymentHistory {
  final PaymentHistoryRepository repository;

  GetPaymentHistory(this.repository);

  Future<List<Payment>> call(String invoiceId) async {
    if (invoiceId.isEmpty) {
      throw InvalidInvoiceIdException('Invoice ID cannot be empty');
    }

    return await repository.getPaymentHistory(invoiceId);
  }
}

class InvalidInvoiceIdException implements Exception {
  final String message;
  InvalidInvoiceIdException(this.message);
  @override
  String toString() => message;
}
