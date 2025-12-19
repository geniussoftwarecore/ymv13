import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/invoice.dart';
import '../controllers/full_invoice_controller.dart';
import '../widgets/services_table.dart';
import '../widgets/parts_table.dart';
import '../widgets/invoice_summary_widget.dart';
import '../widgets/payment_history_widget.dart';
import 'add_payment_screen.dart';

class FullInvoiceScreen extends ConsumerStatefulWidget {
  final String invoiceId;
  final String? userRole;

  const FullInvoiceScreen({
    super.key,
    required this.invoiceId,
    this.userRole,
  });

  @override
  ConsumerState<FullInvoiceScreen> createState() => _FullInvoiceScreenState();
}

class _FullInvoiceScreenState extends ConsumerState<FullInvoiceScreen> {
  late TextEditingController _recipientController;

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(fullInvoiceControllerProvider.notifier).fetchInvoice(widget.invoiceId);
    });
  }

  @override
  void dispose() {
    _recipientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(fullInvoiceControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return PopScope(
      canPop: !(state.isLoading || state.isSending || state.isGeneratingPdf),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Invoice Details'),
          elevation: 0,
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.error != null && state.invoice == null
                ? _buildErrorState(state)
                : state.invoice != null
                    ? _buildInvoiceContent(state, context, isMobile)
                    : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildErrorState(FullInvoiceControllerState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error ?? 'Failed to load invoice',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.read(fullInvoiceControllerProvider.notifier).fetchInvoice(widget.invoiceId);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceContent(
    FullInvoiceControllerState state,
    BuildContext context,
    bool isMobile,
  ) {
    final invoice = state.invoice!;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.error != null && !state.isLoading)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[400]!),
                  ),
                  child: Text(
                    state.error!,
                    style: TextStyle(color: Colors.red[900]),
                  ),
                ),
              ),
            if (state.isSuccess)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[400]!),
                  ),
                  child: Text(
                    state.successMessage ?? 'Success',
                    style: TextStyle(color: Colors.green[900]),
                  ),
                ),
              ),
            _buildInvoiceHeader(invoice),
            const SizedBox(height: 24),
            _buildCustomerAndVehicleInfo(invoice),
            const SizedBox(height: 24),
            ServicesTable(
              services: invoice.services,
              total: invoice.servicesTotal,
            ),
            const SizedBox(height: 24),
            PartsTable(
              parts: invoice.parts,
              total: invoice.partsTotal,
            ),
            const SizedBox(height: 24),
            InvoiceSummaryWidget(invoice: invoice),
            const SizedBox(height: 24),
            PaymentHistoryWidget(payments: invoice.paymentHistory),
            const SizedBox(height: 24),
            _buildActionButtons(invoice, state),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceHeader(Invoice invoice) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice #${invoice.id}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Work Order: ${invoice.workOrderId}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(invoice.status),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    invoice.status.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateColumn(
                  'Issue Date',
                  DateFormat('dd MMM yyyy').format(invoice.issueDate),
                ),
                _buildDateColumn(
                  'Due Date',
                  DateFormat('dd MMM yyyy').format(invoice.dueDate),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateColumn(String label, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.grey,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildCustomerAndVehicleInfo(Invoice invoice) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return isMobile
        ? Column(
            children: [
              _buildInfoCard('Customer Information', invoice.customer),
              const SizedBox(height: 16),
              _buildVehicleCard(invoice.vehicle),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: _buildInfoCard('Customer Information', invoice.customer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildVehicleCard(invoice.vehicle),
              ),
            ],
          );
  }

  Widget _buildInfoCard(String title, CustomerInfo info) {
    final lines = [
      'Name: ${info.name}',
      'Phone: ${info.phone}',
      if (info.email != null) 'Email: ${info.email}',
      if (info.address != null) 'Address: ${info.address}',
    ];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...lines
                .map((line) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        line,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ))
                ,
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleCard(VehicleInfo vehicle) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_car, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Vehicle Information',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              vehicle.displayName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Color: ${vehicle.color}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Plate: ${vehicle.plate}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Invoice invoice, FullInvoiceControllerState state) {
    final isCustomer = widget.userRole?.toLowerCase() == 'customer';
    final isManager = widget.userRole?.toLowerCase() == 'manager';
    final isSales = widget.userRole?.toLowerCase() == 'sales';
    final canSendInvoice = isManager || isSales;
    final canAddPayment = (isManager || isSales) && invoice.remainingAmount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canAddPayment)
          ElevatedButton.icon(
            onPressed: () => _handleAddPayment(invoice),
            icon: const Icon(Icons.add_circle),
            label: const Text('Add Payment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        if (canAddPayment && (isCustomer || canSendInvoice))
          const SizedBox(height: 12),
        if (!isCustomer && !canSendInvoice && !canAddPayment)
          const SizedBox.shrink()
        else if (isCustomer) ...[
          ElevatedButton.icon(
            onPressed: state.isGeneratingPdf
                ? null
                : () => _handleDownloadPdf(invoice, state),
            icon: const Icon(Icons.download),
            label: const Text('Download PDF'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: state.isGeneratingPdf ? null : () => _handlePrint(invoice),
            icon: const Icon(Icons.print),
            label: const Text('Print Invoice'),
          ),
        ] else if (canSendInvoice) ...[
          ElevatedButton.icon(
            onPressed: state.isGeneratingPdf ? null : () => _handleGeneratePdf(invoice, state),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Generate PDF'),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: state.isSending
                ? null
                : () => _showSendDialog(invoice, state),
            icon: const Icon(Icons.send),
            label: const Text('Send Invoice'),
          ),
        ],
      ],
    );
  }

  void _handleAddPayment(Invoice invoice) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPaymentScreen(
          invoice: invoice,
          userId: 'current-user-id',
          onPaymentAdded: () {
            ref.read(fullInvoiceControllerProvider.notifier).fetchInvoice(invoice.id);
          },
        ),
      ),
    );
  }

  Future<void> _handleDownloadPdf(Invoice invoice, FullInvoiceControllerState state) async {
    await ref.read(fullInvoiceControllerProvider.notifier).generatePdf(invoice.id);

    if (mounted && state.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF ready for download')),
      );
    }
  }

  Future<void> _handleGeneratePdf(Invoice invoice, FullInvoiceControllerState state) async {
    await ref.read(fullInvoiceControllerProvider.notifier).generatePdf(invoice.id);

    if (mounted && state.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF generated successfully')),
      );
    }
  }

  void _handlePrint(Invoice invoice) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Printing invoice #${invoice.id}')),
    );
  }

  void _showSendDialog(Invoice invoice, FullInvoiceControllerState state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Invoice'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose how to send the invoice:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _buildSendMethodButton(
              'WhatsApp',
              Icons.chat_bubble,
              Colors.green,
              () => _sendViaMethod('whatsapp', invoice, state),
            ),
            const SizedBox(height: 12),
            _buildSendMethodButton(
              'Email',
              Icons.mail,
              Colors.blue,
              () => _sendViaMethod('email', invoice, state),
            ),
            const SizedBox(height: 12),
            _buildSendMethodButton(
              'SMS',
              Icons.sms,
              Colors.orange,
              () => _sendViaMethod('sms', invoice, state),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildSendMethodButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
    );
  }

  Future<void> _sendViaMethod(String method, Invoice invoice, FullInvoiceControllerState state) async {
    Navigator.pop(context);

    String recipient = '';
    if (method == 'email') {
      recipient = invoice.customer.email ?? '';
    } else if (method == 'whatsapp' || method == 'sms') {
      recipient = invoice.customer.phone;
    }

    if (recipient.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No $method contact information available')),
      );
      return;
    }

    await ref.read(fullInvoiceControllerProvider.notifier).sendInvoice(
          invoiceId: invoice.id,
          method: method,
          recipient: recipient,
        );
  }

  Color _getStatusColor(InvoiceStatus status) {
    return switch (status) {
      InvoiceStatus.draft => Colors.grey,
      InvoiceStatus.issued => Colors.blue,
      InvoiceStatus.paid => Colors.green,
      InvoiceStatus.overdue => Colors.red,
      InvoiceStatus.cancelled => Colors.grey,
    };
  }
}
