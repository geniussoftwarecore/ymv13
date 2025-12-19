import '../entities/send_status_entity.dart';

abstract class SendInvoiceRepository {
  Future<void> sendInvoice({
    required String invoiceId,
    required SendChannel channel,
    required String message,
    String? subject,
  });

  Future<SendStatus?> getLastSendStatus(String invoiceId);
}
