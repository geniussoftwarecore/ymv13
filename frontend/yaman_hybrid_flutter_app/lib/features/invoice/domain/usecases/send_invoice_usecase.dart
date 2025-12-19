import '../entities/send_status_entity.dart';
import '../repositories/send_invoice_repository.dart';

class SendInvoice {
  final SendInvoiceRepository repository;

  SendInvoice(this.repository);

  Future<void> call({
    required String invoiceId,
    required SendChannel channel,
    required String message,
    String? subject,
  }) async {
    return repository.sendInvoice(
      invoiceId: invoiceId,
      channel: channel,
      message: message,
      subject: subject,
    );
  }
}
