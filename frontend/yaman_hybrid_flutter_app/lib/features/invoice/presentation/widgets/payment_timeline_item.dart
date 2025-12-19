import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/payment.dart';

class PaymentTimelineItem extends StatelessWidget {
  final Payment payment;
  final bool isLast;

  const PaymentTimelineItem({
    super.key,
    required this.payment,
    required this.isLast,
  });

  Color _getMethodColor() {
    return switch (payment.method) {
      PaymentMethod.cash => Colors.green,
      PaymentMethod.pos => Colors.blue,
      PaymentMethod.bank => Colors.purple,
    };
  }

  IconData _getMethodIcon() {
    return switch (payment.method) {
      PaymentMethod.cash => Icons.local_atm,
      PaymentMethod.pos => Icons.credit_card,
      PaymentMethod.bank => Icons.account_balance,
    };
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');
    final formattedDate = dateFormat.format(payment.recordedAt);

    return SizedBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getMethodColor().withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getMethodIcon(),
                  color: _getMethodColor(),
                  size: 20,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 80,
                  color: Colors.grey[300],
                  margin: const EdgeInsets.only(top: 8),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formattedDate,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Added by: ${payment.recordedBy}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getMethodColor().withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _getMethodColor().withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        payment.method.displayName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: _getMethodColor(),
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount: ${payment.amount.toStringAsFixed(2)} SAR',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _getMethodColor(),
                            ),
                      ),
                      if (payment.reference != null && payment.reference!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Ref: ',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Expanded(
                              child: Text(
                                payment.reference!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontFamily: 'monospace',
                                      color: Colors.grey[700],
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (payment.note != null && payment.note!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Note: ',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Expanded(
                              child: Text(
                                payment.note!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[700],
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
