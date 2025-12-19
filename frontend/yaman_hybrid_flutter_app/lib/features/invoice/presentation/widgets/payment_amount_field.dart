import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PaymentAmountField extends StatefulWidget {
  final TextEditingController controller;
  final double maxAmount;
  final double currentPaid;
  final double invoiceTotal;
  final Function(double) onAmountChanged;

  const PaymentAmountField({
    super.key,
    required this.controller,
    required this.maxAmount,
    required this.currentPaid,
    required this.invoiceTotal,
    required this.onAmountChanged,
  });

  @override
  State<PaymentAmountField> createState() => _PaymentAmountFieldState();
}

class _PaymentAmountFieldState extends State<PaymentAmountField> {
  String? _errorText;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_validateAmount);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_validateAmount);
    super.dispose();
  }

  void _validateAmount() {
    final value = _parseAmount(widget.controller.text);

    setState(() {
      if (value == null || value == 0) {
        _errorText = 'Enter an amount';
      } else if (value > widget.maxAmount) {
        _errorText = 'Amount cannot exceed remaining balance (${widget.maxAmount.toStringAsFixed(2)} SAR)';
      } else {
        _errorText = null;
      }
    });

    final validAmount = (value != null && value > 0 && value <= widget.maxAmount) ? value : 0.0;
    widget.onAmountChanged(validAmount);
  }

  double? _parseAmount(String text) {
    try {
      return text.isEmpty ? null : double.parse(text);
    } catch (e) {
      return null;
    }
  }

  void _setMaxAmount() {
    widget.controller.text = widget.maxAmount.toStringAsFixed(2);
  }

  void _clearAmount() {
    widget.controller.clear();
  }

  @override
  Widget build(BuildContext context) {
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
                Text(
                  'Payment Amount',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _setMaxAmount,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Max'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _clearAmount,
                      icon: const Icon(Icons.clear, size: 18),
                      label: const Text('Clear'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
              ],
              decoration: InputDecoration(
                hintText: '0.00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                filled: true,
                fillColor: Colors.grey[50],
                prefixIcon: const Icon(Icons.attach_money),
                suffixText: 'SAR',
                errorText: _errorText,
                errorMaxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            _buildBalanceInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Invoice Total',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '${widget.invoiceTotal.toStringAsFixed(2)} SAR',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Already Paid',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '${widget.currentPaid.toStringAsFixed(2)} SAR',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 1,
            color: Colors.blue[300],
            margin: const EdgeInsets.symmetric(vertical: 4),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Remaining',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
              ),
              Text(
                '${widget.maxAmount.toStringAsFixed(2)} SAR',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
