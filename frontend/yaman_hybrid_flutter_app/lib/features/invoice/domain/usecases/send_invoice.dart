import '../repositories/invoice_repository.dart';

class SendInvoice {
  final InvoiceRepository repository;

  SendInvoice(this.repository);

  Future<void> call({
    required String invoiceId,
    required String method,
    required String recipient,
  }) async {
    if (invoiceId.isEmpty) {
      throw InvalidInvoiceIdException('Invoice ID cannot be empty');
    }
    if (method.isEmpty) {
      throw InvalidMethodException('Send method cannot be empty');
    }
    if (recipient.isEmpty) {
      throw InvalidRecipientException('Recipient cannot be empty');
    }

    await repository.sendInvoice(
      invoiceId: invoiceId,
      method: method,
      recipient: recipient,
    );
  }
}

class InvalidInvoiceIdException implements Exception {
  final String message;
  InvalidInvoiceIdException(this.message);
  @override
  String toString() => message;
}

class InvalidMethodException implements Exception {
  final String message;
  InvalidMethodException(this.message);
  @override
  String toString() => message;
}

class InvalidRecipientException implements Exception {
  final String message;
  InvalidRecipientException(this.message);
  @override
  String toString() => message;
}
