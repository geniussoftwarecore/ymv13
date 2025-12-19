import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/send_status_entity.dart';
import '../controllers/send_invoice_controller.dart';
import '../widgets/message_editor.dart';
import '../widgets/pdf_preview_small.dart';
import '../widgets/send_channel_selector.dart';

class SendInvoiceScreen extends ConsumerStatefulWidget {
  final Invoice invoice;

  const SendInvoiceScreen({
    super.key,
    required this.invoice,
  });

  @override
  ConsumerState<SendInvoiceScreen> createState() => _SendInvoiceScreenState();
}

class _SendInvoiceScreenState extends ConsumerState<SendInvoiceScreen> {
  SendChannel? _selectedChannel;
  String _whatsappMessage = '';
  String _emailSubject = '';
  String _emailMessage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sendInvoiceControllerProvider.notifier).fetchPdfFile(
            widget.invoice.id,
          );
      _initializeMessages();
    });
  }

  void _initializeMessages() {
    final invoiceId = widget.invoice.id;
    final customerName = widget.invoice.customer.name;
    final total = widget.invoice.total;

    _whatsappMessage =
        'Hi $customerName,\n\nPlease find the invoice attached.\n\nInvoice ID: $invoiceId\nTotal Amount: $total\n\nThank you!';

    _emailSubject = 'Invoice $invoiceId - ${widget.invoice.total}';
    _emailMessage =
        'Dear $customerName,\n\nPlease find your invoice attached below.\n\nInvoice ID: $invoiceId\nDue Date: ${DateFormat('MMM dd, yyyy').format(widget.invoice.dueDate)}\nTotal Amount: $total\n\nThank you for your business!\n\nBest regards';
  }

  void _handleMessageChanged(String message, String? subject) {
    setState(() {
      if (_selectedChannel == SendChannel.whatsapp) {
        _whatsappMessage = message;
      } else {
        _emailMessage = message;
        _emailSubject = subject ?? '';
      }
    });
  }

  Future<void> _handleSend() async {
    if (_selectedChannel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a sending method')),
      );
      return;
    }

    final message =
        _selectedChannel == SendChannel.whatsapp ? _whatsappMessage : _emailMessage;
    final subject =
        _selectedChannel == SendChannel.email ? _emailSubject : null;

    await ref.read(sendInvoiceControllerProvider.notifier).sendInvoice(
          invoiceId: widget.invoice.id,
          channel: _selectedChannel!,
          message: message,
          subject: subject,
        );

    if (mounted) {
      final state = ref.read(sendInvoiceControllerProvider);
      if (state.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.successMessage ?? 'Invoice sent successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        ref.read(sendInvoiceControllerProvider.notifier).clearSuccess();

        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      } else if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error ?? 'Failed to send invoice'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sendInvoiceControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Invoice'),
        elevation: 0,
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(context),
                    const SizedBox(height: 24),
                    if (state.pdfFile != null)
                      PdfPreviewSmall(
                        thumbnailUrl: state.pdfFile!.thumbnailUrl,
                        downloadUrl: state.pdfFile!.downloadUrl,
                        viewUrl: state.pdfFile!.viewUrl,
                        invoiceId: widget.invoice.id,
                      ),
                    if (state.pdfFile != null) const SizedBox(height: 24),
                    SendChannelSelector(
                      selectedChannel: _selectedChannel,
                      onChannelChanged: (channel) {
                        setState(() => _selectedChannel = channel);
                      },
                    ),
                    const SizedBox(height: 24),
                    if (_selectedChannel != null)
                      MessageEditor(
                        channel: _selectedChannel!,
                        initialMessage: _selectedChannel == SendChannel.whatsapp
                            ? _whatsappMessage
                            : _emailMessage,
                        initialSubject: _emailSubject,
                        onMessageChanged: _handleMessageChanged,
                      ),
                    if (_selectedChannel != null) const SizedBox(height: 24),
                    if (state.lastSendStatus != null)
                      _buildLastSendStatusCard(context),
                    if (state.lastSendStatus != null)
                      const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: state.isSending ? null : _handleSend,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: state.isSending
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text('Send Invoice'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice #${widget.invoice.id}',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.invoice.customer.name,
                      style: Theme.of(context).textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Text(
                'SAR ${widget.invoice.total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  widget.invoice.customer.phone,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Icon(Icons.email, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.invoice.customer.email ?? 'N/A',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLastSendStatusCard(BuildContext context) {
    final status = ref.read(sendInvoiceControllerProvider).lastSendStatus;
    if (status == null) return const SizedBox.shrink();

    final isSuccess = status.result == SendResult.success;
    final statusColor = isSuccess ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last Send Status',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.info,
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${status.channel.displayName} • ${status.result.displayName}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      DateFormat('MMM dd, yyyy • hh:mm a')
                          .format(status.sentAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (status.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              status.errorMessage!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red[700],
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
