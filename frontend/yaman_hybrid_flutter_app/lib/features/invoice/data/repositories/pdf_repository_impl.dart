import '../../domain/entities/pdf_file.dart';
import '../../domain/repositories/pdf_repository.dart';
import '../datasources/pdf_remote_datasource.dart';
import '../models/pdf_model.dart';

class PdfRepositoryImpl implements PdfRepository {
  final PdfRemoteDataSource remoteDataSource;

  PdfRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PdfFile> generatePdf(String invoiceId) async {
    try {
      final model = await remoteDataSource.generatePdf(invoiceId);
      return model.toDomain();
    } on PdfRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to generate PDF: ${e.toString()}');
    }
  }

  @override
  Future<PdfFile> getPdf(String invoiceId) async {
    try {
      final model = await remoteDataSource.getPdf(invoiceId);
      return model.toDomain();
    } on PdfRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to get PDF: ${e.toString()}');
    }
  }

  @override
  Future<void> sendPdf(SendPdfRequest request) async {
    try {
      final requestModel = SendPdfRequestModel.fromDomain(request);
      await remoteDataSource.sendPdf(requestModel);
    } on PdfRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to send PDF: ${e.toString()}');
    }
  }
}
