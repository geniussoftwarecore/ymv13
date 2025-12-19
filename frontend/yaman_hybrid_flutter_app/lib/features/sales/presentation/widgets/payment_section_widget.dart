import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../sales/data/models/delivery_model.dart';

class PaymentSectionWidget extends ConsumerStatefulWidget {
  final double remainingAmount;
  final List<PaymentRecord> recordedPayments;
  final bool isLoading;
  final Function(double, PaymentMethod, String?) onPaymentRecorded;

  const PaymentSectionWidget({
    super.key,
    required this.remainingAmount,
    required this.recordedPayments,
    required this.isLoading,
    required this.onPaymentRecorded,
  });

  @override
  ConsumerState<PaymentSectionWidget> createState() => _PaymentSectionWidgetState();
}

class _PaymentSectionWidgetState extends ConsumerState<PaymentSectionWidget> {
  late TextEditingController _amountController;
  late TextEditingController _referenceController;
  PaymentMethod _selectedMethod = PaymentMethod.cash;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _referenceController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _handleRecordPayment() {
    final amount = double.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال مبلغ صحيح')),
      );
      return;
    }

    if (amount > widget.remainingAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('المبلغ المدخل أكبر من المتبقي (د.إ${widget.remainingAmount.toStringAsFixed(2)})'),
        ),
      );
      return;
    }

    widget.onPaymentRecorded(
      amount,
      _selectedMethod,
      _referenceController.text.isNotEmpty ? _referenceController.text : null,
    );

    _amountController.clear();
    _referenceController.clear();
    setState(() {
      _selectedMethod = PaymentMethod.cash;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.remainingAmount <= 0.01) {
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        color: Colors.green[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[700], size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تم الدفع بالكامل',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تم استيفاء جميع المبالغ المستحقة',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'تسجيل الدفع',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(26),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'المتبقي: د.إ${widget.remainingAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'طريقة الدفع',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: PaymentMethod.values.map((method) {
                return ChoiceChip(
                  label: Text(method.displayName),
                  selected: _selectedMethod == method,
                  onSelected: widget.isLoading
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _selectedMethod = method;
                            }
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              enabled: !widget.isLoading,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'المبلغ (د.إ)',
                hintText: 'أدخل المبلغ',
                prefixText: 'د.إ ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            if (_selectedMethod != PaymentMethod.cash) ...[
              TextField(
                controller: _referenceController,
                enabled: !widget.isLoading,
                decoration: InputDecoration(
                  labelText: 'رقم المرجع',
                  hintText: 'رقم الإيصال أو رقم التحويل',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.isLoading ? null : _handleRecordPayment,
                icon: widget.isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.add_circle),
                label: const Text('إضافة الدفع'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  disabledBackgroundColor: Colors.grey[400],
                ),
              ),
            ),
            if (widget.recordedPayments.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              const Text(
                'الدفعات المسجلة',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.recordedPayments.length,
                separatorBuilder: (context, index) => const Divider(height: 12),
                itemBuilder: (context, index) {
                  final payment = widget.recordedPayments[index];
                  return _buildPaymentRow(payment);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentRow(PaymentRecord payment) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                payment.method.displayName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                'د.إ${payment.amount.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF2E7D32)),
              ),
              if (payment.reference != null && payment.reference!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'المرجع: ${payment.reference}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
        Text(
          payment.recordedAt.toLocal().toString().split('.')[0],
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
