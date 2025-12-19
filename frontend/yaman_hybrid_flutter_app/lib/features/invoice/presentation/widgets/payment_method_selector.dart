import 'package:flutter/material.dart';
import '../../domain/entities/payment.dart';

class PaymentMethodSelector extends StatefulWidget {
  final PaymentMethod selectedMethod;
  final Function(PaymentMethod) onMethodChanged;
  final TextEditingController referenceController;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.referenceController,
  });

  @override
  State<PaymentMethodSelector> createState() => _PaymentMethodSelectorState();
}

class _PaymentMethodSelectorState extends State<PaymentMethodSelector> {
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
            Text(
              'Payment Method',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildMethodOption(
              PaymentMethod.cash,
              'Cash',
              Icons.local_atm,
            ),
            const SizedBox(height: 12),
            _buildMethodOption(
              PaymentMethod.pos,
              'POS / Card',
              Icons.credit_card,
            ),
            const SizedBox(height: 12),
            _buildMethodOption(
              PaymentMethod.bank,
              'Bank Transfer',
              Icons.account_balance,
            ),
            if (widget.selectedMethod == PaymentMethod.bank) ...[
              const SizedBox(height: 16),
              _buildReferenceField(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMethodOption(PaymentMethod method, String label, IconData icon) {
    return Material(
      child: InkWell(
        onTap: () => widget.onMethodChanged(method),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Radio<PaymentMethod>(
                value: method,
                groupValue: widget.selectedMethod, // ignore: deprecated_member_use
                onChanged: (value) { // ignore: deprecated_member_use
                  if (value != null) {
                    widget.onMethodChanged(value);
                  }
                },
              ),
              const SizedBox(width: 12),
              Icon(icon, size: 24),
              const SizedBox(width: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferenceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reference Number',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: widget.referenceController,
          decoration: InputDecoration(
            hintText: 'Enter bank reference or transaction ID',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: const Icon(Icons.receipt),
          ),
        ),
      ],
    );
  }
}
