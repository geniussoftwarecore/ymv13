import '../entities/pdf_file.dart';
import '../repositories/pdf_repository.dart';

class GetPdf {
  final PdfRepository repository;

  GetPdf(this.repository);

  Future<PdfFile> call(String invoiceId) async {
    if (invoiceId.isEmpty) {
      throw InvalidInvoiceIdException('Invoice ID cannot be empty');
    }

    return await repository.getPdf(invoiceId);
  }
}

class InvalidInvoiceIdException implements Exception {
  final String message;
  InvalidInvoiceIdException(this.message);
  @override
  String toString() => message;
}
