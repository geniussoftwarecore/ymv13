import '../entities/invoice.dart';

abstract class InvoiceRepository {
  Future<Invoice> getInvoiceDetails(String invoiceId);
  Future<String> generatePdf(String invoiceId);
  Future<void> sendInvoice({
    required String invoiceId,
    required String method,
    required String recipient,
  });
}
