import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class AddPayment {
  final PaymentRepository repository;

  AddPayment(this.repository);

  Future<Payment> call(PaymentRequest request) async {
    if (request.invoiceId.isEmpty) {
      throw InvalidInvoiceIdException('Invoice ID cannot be empty');
    }
    if (request.amount <= 0) {
      throw InvalidAmountException('Amount must be greater than 0');
    }
    if (request.userId.isEmpty) {
      throw InvalidUserIdException('User ID cannot be empty');
    }

    return await repository.addPayment(request);
  }
}

class InvalidInvoiceIdException implements Exception {
  final String message;
  InvalidInvoiceIdException(this.message);
  @override
  String toString() => message;
}

class InvalidAmountException implements Exception {
  final String message;
  InvalidAmountException(this.message);
  @override
  String toString() => message;
}

class InvalidUserIdException implements Exception {
  final String message;
  InvalidUserIdException(this.message);
  @override
  String toString() => message;
}
