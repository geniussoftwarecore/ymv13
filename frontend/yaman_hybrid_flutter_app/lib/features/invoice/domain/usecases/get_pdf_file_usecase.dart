import '../entities/pdf_file.dart';
import '../repositories/pdf_repository.dart';

class GetPdfFile {
  final PdfRepository repository;

  GetPdfFile(this.repository);

  Future<PdfFile> call(String invoiceId) async {
    return repository.getPdf(invoiceId);
  }
}
