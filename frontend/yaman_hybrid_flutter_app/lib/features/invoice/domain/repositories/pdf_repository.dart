import '../entities/pdf_file.dart';

abstract class PdfRepository {
  Future<PdfFile> generatePdf(String invoiceId);
  Future<PdfFile> getPdf(String invoiceId);
  Future<void> sendPdf(SendPdfRequest request);
}
