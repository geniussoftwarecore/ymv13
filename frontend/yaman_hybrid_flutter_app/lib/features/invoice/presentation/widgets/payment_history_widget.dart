import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/invoice.dart';

class PaymentHistoryWidget extends StatelessWidget {
  final List<PaymentEntry> payments;

  const PaymentHistoryWidget({
    super.key,
    required this.payments,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment History',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (payments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.payment,
                        size: 48,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No payments recorded',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                ),
              )
            else if (isMobile)
              _buildMobilePaymentsList(context)
            else
              _buildDesktopPaymentsTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopPaymentsTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateColor.resolveWith(
          (states) => Colors.grey[100]!,
        ),
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Amount'), numeric: true),
          DataColumn(label: Text('Method')),
          DataColumn(label: Text('Recorded By')),
        ],
        rows: payments
            .map(
              (payment) => DataRow(
                cells: [
                  DataCell(
                    Text(
                      DateFormat('dd MMM yyyy, HH:mm').format(payment.date),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${payment.amount.toStringAsFixed(2)} SAR',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPaymentMethodColor(payment.method),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _capitalizePaymentMethod(payment.method),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 120,
                      child: Text(payment.recordedBy),
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildMobilePaymentsList(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: payments.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final payment = payments[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('dd MMM yyyy').format(payment.date),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '${payment.amount.toStringAsFixed(2)} SAR',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getPaymentMethodColor(payment.method),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _capitalizePaymentMethod(payment.method),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'By: ${payment.recordedBy}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getPaymentMethodColor(String method) {
    return switch (method.toLowerCase()) {
      'cash' => Colors.green,
      'pos' => Colors.blue,
      'bank_transfer' => Colors.purple,
      'cheque' => Colors.orange,
      'card' => Colors.indigo,
      _ => Colors.grey,
    };
  }

  String _capitalizePaymentMethod(String method) {
    return switch (method.toLowerCase()) {
      'cash' => 'Cash',
      'pos' => 'POS',
      'bank_transfer' => 'Bank Transfer',
      'cheque' => 'Cheque',
      'card' => 'Card',
      _ => method,
    };
  }
}
