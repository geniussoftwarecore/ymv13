import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/payment.dart';
import '../controllers/add_payment_controller.dart';
import '../widgets/payment_amount_field.dart';
import '../widgets/payment_method_selector.dart';

class AddPaymentScreen extends ConsumerStatefulWidget {
  final Invoice invoice;
  final String userId;
  final VoidCallback onPaymentAdded;

  const AddPaymentScreen({
    super.key,
    required this.invoice,
    required this.userId,
    required this.onPaymentAdded,
  });

  @override
  ConsumerState<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends ConsumerState<AddPaymentScreen> {
  late TextEditingController _amountController;
  late TextEditingController _referenceController;
  late TextEditingController _noteController;

  PaymentMethod _selectedMethod = PaymentMethod.cash;
  double _paymentAmount = 0.0;
  bool _showNoteField = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _referenceController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleAmountChanged(double amount) {
    setState(() => _paymentAmount = amount);
  }

  void _handleMethodChanged(PaymentMethod method) {
    setState(() => _selectedMethod = method);
    if (method != PaymentMethod.bank) {
      _referenceController.clear();
    }
  }

  void _handleSubmitPayment() async {
    if (_paymentAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid payment amount')),
      );
      return;
    }

    if (_selectedMethod == PaymentMethod.bank && _referenceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the bank reference number')),
      );
      return;
    }

    await ref.read(addPaymentControllerProvider.notifier).submitPayment(
          invoiceId: widget.invoice.id,
          amount: _paymentAmount,
          method: _selectedMethod,
          userId: widget.userId,
          reference: _selectedMethod == PaymentMethod.bank
              ? _referenceController.text
              : null,
          note: _showNoteField ? _noteController.text : null,
        );

    if (mounted) {
      final state = ref.read(addPaymentControllerProvider);
      if (state.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.successMessage ?? 'Payment added successfully'),
            backgroundColor: Colors.green,
          ),
        );

        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            widget.onPaymentAdded();
            Navigator.pop(context, true);
          }
        });
      } else if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error ?? 'Failed to add payment'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addPaymentControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return PopScope(
      canPop: !state.isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Payment'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 24),
                PaymentAmountField(
                  controller: _amountController,
                  maxAmount: widget.invoice.remainingAmount,
                  currentPaid: widget.invoice.paidAmount,
                  invoiceTotal: widget.invoice.total,
                  onAmountChanged: _handleAmountChanged,
                ),
                const SizedBox(height: 24),
                PaymentMethodSelector(
                  selectedMethod: _selectedMethod,
                  onMethodChanged: _handleMethodChanged,
                  referenceController: _referenceController,
                ),
                const SizedBox(height: 24),
                _buildNoteSection(),
                const SizedBox(height: 24),
                if (_paymentAmount > 0) ...[
                  _buildPaymentPreview(),
                  const SizedBox(height: 24),
                ],
                if (state.error != null && !state.isSubmitting)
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
                _buildActionButtons(state),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice #${widget.invoice.id}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Customer: ${widget.invoice.customer.name}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.red[300]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Outstanding Balance',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.red[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '${widget.invoice.remainingAmount.toStringAsFixed(2)} SAR',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.red[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteSection() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: _showNoteField,
              onChanged: (value) => setState(() => _showNoteField = value ?? false),
              title: Text(
                'Add Payment Note',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            if (_showNoteField) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter any additional notes about this payment...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentPreview() {
    final newPaidAmount = widget.invoice.paidAmount + _paymentAmount;
    final newRemainingAmount =
        widget.invoice.remainingAmount - _paymentAmount;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Preview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildPreviewRow(
              'Payment Amount',
              '${_paymentAmount.toStringAsFixed(2)} SAR',
              Colors.green,
            ),
            const SizedBox(height: 8),
            _buildPreviewRow(
              'Current Paid',
              '${widget.invoice.paidAmount.toStringAsFixed(2)} SAR',
              null,
            ),
            const SizedBox(height: 8),
            Container(
              height: 1,
              color: Colors.grey[300],
              margin: const EdgeInsets.symmetric(vertical: 4),
            ),
            const SizedBox(height: 8),
            _buildPreviewRow(
              'New Total Paid',
              '${newPaidAmount.toStringAsFixed(2)} SAR',
              Colors.blue,
              isBold: true,
            ),
            const SizedBox(height: 8),
            _buildPreviewRow(
              'Remaining Balance',
              '${newRemainingAmount.toStringAsFixed(2)} SAR',
              newRemainingAmount > 0 ? Colors.red : Colors.green,
              isBold: true,
            ),
            if (newRemainingAmount <= 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.green[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[700], size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Invoice will be paid in full after this payment',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.green[700],
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(
    String label,
    String value,
    Color? color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(AddPaymentControllerState state) {
    final isValid = _paymentAmount > 0 &&
        (_selectedMethod != PaymentMethod.bank ||
            _referenceController.text.isNotEmpty);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: state.isSubmitting ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: isValid && !state.isSubmitting ? _handleSubmitPayment : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: state.isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Add Payment (${_paymentAmount.toStringAsFixed(2)} SAR)',
                    style: const TextStyle(color: Colors.white),
                  ),
          ),
        ),
      ],
    );
  }
}
