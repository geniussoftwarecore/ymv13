import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class GetInvoiceDetails {
  final InvoiceRepository repository;

  GetInvoiceDetails(this.repository);

  Future<Invoice> call(String invoiceId) async {
    if (invoiceId.isEmpty) {
      throw InvalidInvoiceIdException('Invoice ID cannot be empty');
    }
    return await repository.getInvoiceDetails(invoiceId);
  }
}

class InvalidInvoiceIdException implements Exception {
  final String message;
  InvalidInvoiceIdException(this.message);
  @override
  String toString() => message;
}
