import '../entities/pdf_file.dart';
import '../repositories/pdf_repository.dart';

class SendPdf {
  final PdfRepository repository;

  SendPdf(this.repository);

  Future<void> call(SendPdfRequest request) async {
    if (request.invoiceId.isEmpty) {
      throw InvalidInvoiceIdException('Invoice ID cannot be empty');
    }
    if (request.recipient.isEmpty) {
      throw InvalidRecipientException('Recipient cannot be empty');
    }
    if (request.method.isEmpty) {
      throw InvalidMethodException('Send method cannot be empty');
    }

    return await repository.sendPdf(request);
  }
}

class InvalidInvoiceIdException implements Exception {
  final String message;
  InvalidInvoiceIdException(this.message);
  @override
  String toString() => message;
}

class InvalidRecipientException implements Exception {
  final String message;
  InvalidRecipientException(this.message);
  @override
  String toString() => message;
}

class InvalidMethodException implements Exception {
  final String message;
  InvalidMethodException(this.message);
  @override
  String toString() => message;
}
