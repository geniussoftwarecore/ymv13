import 'package:flutter/material.dart';

class PaymentHeaderCard extends StatelessWidget {
  final String invoiceId;
  final String customerName;
  final double totalPaid;
  final double remainingAmount;

  const PaymentHeaderCard({
    super.key,
    required this.invoiceId,
    required this.customerName,
    required this.totalPaid,
    required this.remainingAmount,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice #$invoiceId',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Customer: $customerName',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Paid',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.green[700],
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${totalPaid.toStringAsFixed(2)} SAR',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: remainingAmount > 0 ? Colors.red[50] : Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: remainingAmount > 0 ? Colors.red[200]! : Colors.green[200]!,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          remainingAmount > 0 ? 'Outstanding' : 'Fully Paid',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: remainingAmount > 0 ? Colors.red[700] : Colors.green[700],
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${remainingAmount.toStringAsFixed(2)} SAR',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: remainingAmount > 0 ? Colors.red[700] : Colors.green[700],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
