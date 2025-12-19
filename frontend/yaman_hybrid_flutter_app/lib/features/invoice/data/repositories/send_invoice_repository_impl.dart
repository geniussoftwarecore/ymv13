import '../../domain/entities/send_status_entity.dart';
import '../../domain/repositories/send_invoice_repository.dart';
import '../datasources/send_invoice_remote_datasource.dart';

class SendInvoiceRepositoryImpl implements SendInvoiceRepository {
  final SendInvoiceRemoteDataSource remoteDataSource;

  SendInvoiceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> sendInvoice({
    required String invoiceId,
    required SendChannel channel,
    required String message,
    String? subject,
  }) async {
    return remoteDataSource.sendInvoice(
      invoiceId: invoiceId,
      channel: channel.name,
      message: message,
      subject: subject,
    );
  }

  @override
  Future<SendStatus?> getLastSendStatus(String invoiceId) async {
    final model = await remoteDataSource.getLastSendStatus(invoiceId);
    return model?.toEntity();
  }
}
