import 'package:flutter/material.dart';
import '../../domain/entities/invoice.dart';

class InvoiceSummaryWidget extends StatelessWidget {
  final Invoice invoice;

  const InvoiceSummaryWidget({
    super.key,
    required this.invoice,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Invoice Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              context,
              'Services',
              '${invoice.servicesTotal.toStringAsFixed(2)} SAR',
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              context,
              'Spare Parts',
              '${invoice.partsTotal.toStringAsFixed(2)} SAR',
            ),
            const SizedBox(height: 12),
            if (invoice.discountAmount != null && invoice.discountAmount! > 0)
              _buildSummaryRow(
                context,
                'Discount',
                '-${invoice.discountAmount!.toStringAsFixed(2)} SAR',
                isHighlight: true,
              ),
            if (invoice.discountPercentage != null && invoice.discountPercentage! > 0) ...[
              const SizedBox(height: 4),
              Text(
                '(${invoice.discountPercentage!.toStringAsFixed(1)}%)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ],
            if ((invoice.discountAmount ?? 0) > 0) const SizedBox(height: 12),
            _buildSummaryRow(
              context,
              'Subtotal',
              '${(invoice.servicesTotal + invoice.partsTotal - (invoice.discountAmount ?? 0)).toStringAsFixed(2)} SAR',
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              context,
              'VAT (${invoice.vatPercentage.toStringAsFixed(0)}%)',
              '${invoice.vat.toStringAsFixed(2)} SAR',
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            _buildSummaryRow(
              context,
              'Total Amount Due',
              '${invoice.total.toStringAsFixed(2)} SAR',
              isBold: true,
              size: 18,
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              context,
              'Paid Amount',
              '${invoice.paidAmount.toStringAsFixed(2)} SAR',
              size: 16,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: invoice.remainingAmount > 0 ? Colors.red[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: invoice.remainingAmount > 0 ? Colors.red[300]! : Colors.green[300]!,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Remaining Balance',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: invoice.remainingAmount > 0 ? Colors.red[700] : Colors.green[700],
                        ),
                  ),
                  Text(
                    '${invoice.remainingAmount.toStringAsFixed(2)} SAR',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: invoice.remainingAmount > 0 ? Colors.red[700] : Colors.green[700],
                          fontSize: 16,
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

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
    bool isHighlight = false,
    double size = 14,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? Colors.red : null,
                fontSize: size,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? Colors.red : Colors.blue[700],
                fontSize: size,
              ),
        ),
      ],
    );
  }
}
