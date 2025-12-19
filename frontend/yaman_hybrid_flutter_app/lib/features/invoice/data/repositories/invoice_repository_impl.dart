import '../../domain/entities/invoice.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../datasources/invoice_remote_datasource.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceRemoteDataSource remoteDataSource;

  InvoiceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Invoice> getInvoiceDetails(String invoiceId) async {
    try {
      final model = await remoteDataSource.getInvoiceDetails(invoiceId);
      return model.toDomain();
    } on InvoiceRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to get invoice: ${e.toString()}');
    }
  }

  @override
  Future<String> generatePdf(String invoiceId) async {
    try {
      return await remoteDataSource.generatePdf(invoiceId);
    } on InvoiceRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to generate PDF: ${e.toString()}');
    }
  }

  @override
  Future<void> sendInvoice({
    required String invoiceId,
    required String method,
    required String recipient,
  }) async {
    try {
      await remoteDataSource.sendInvoice(
        invoiceId: invoiceId,
        method: method,
        recipient: recipient,
      );
    } on InvoiceRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to send invoice: ${e.toString()}');
    }
  }
}
