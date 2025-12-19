import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/financial_dashboard_entity.dart';

class RecentPaymentsTable extends StatelessWidget {
  final List<RecentPayment> payments;

  const RecentPaymentsTable({super.key, required this.payments});

  Color _getMethodColor(String method) {
    return switch (method.toLowerCase()) {
      'cash' => Colors.green,
      'pos' || 'card' => Colors.blue,
      'bank' || 'bank_transfer' => Colors.purple,
      _ => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return _buildEmptyState(context);
    }

    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Recent Payments',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          if (!isMobile)
            _buildDesktopTable(context)
          else
            _buildMobileList(context),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          DataColumn(
            label: Text(
              'Date',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          DataColumn(
            label: Text(
              'Customer',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          DataColumn(
            label: Text(
              'Amount',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          DataColumn(
            label: Text(
              'Method',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          DataColumn(
            label: Text(
              'Recorded By',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
        rows: payments.map((payment) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  DateFormat('MMM dd, yyyy').format(payment.recordedAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              DataCell(
                Text(
                  payment.customerName,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              DataCell(
                Text(
                  'SAR ${payment.amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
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
                    color: _getMethodColor(payment.method).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: _getMethodColor(payment.method).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    payment.method,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getMethodColor(payment.method),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              DataCell(
                Text(
                  payment.recordedBy,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobileList(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final payment = payments[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      payment.customerName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            _getMethodColor(payment.method).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color:
                              _getMethodColor(payment.method).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        payment.method,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _getMethodColor(payment.method),
                              fontSize: 10,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('MMM dd, yyyy').format(payment.recordedAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    Text(
                      'SAR ${payment.amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.payment, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No recent payments',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
