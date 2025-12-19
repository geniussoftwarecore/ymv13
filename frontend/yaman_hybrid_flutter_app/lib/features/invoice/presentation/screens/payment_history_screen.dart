import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/payment.dart';
import '../controllers/payment_history_controller.dart';
import '../widgets/payment_header_card.dart';
import '../widgets/payment_timeline_item.dart';

class PaymentHistoryScreen extends ConsumerStatefulWidget {
  final Invoice invoice;

  const PaymentHistoryScreen({
    super.key,
    required this.invoice,
  });

  @override
  ConsumerState<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends ConsumerState<PaymentHistoryScreen> {
  PaymentMethod? _selectedMethodFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paymentHistoryControllerProvider.notifier).fetchPaymentHistory(widget.invoice.id);
    });
  }

  List<Payment> _getFilteredPayments(List<Payment> payments) {
    if (_selectedMethodFilter == null) {
      return payments;
    }
    return payments.where((p) => p.method == _selectedMethodFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentHistoryControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;
    final filteredPayments = _getFilteredPayments(state.payments);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment History'),
        elevation: 0,
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : state.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load payment history',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.error!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(paymentHistoryControllerProvider.notifier).fetchPaymentHistory(widget.invoice.id);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PaymentHeaderCard(
                          invoiceId: widget.invoice.id,
                          customerName: widget.invoice.customer.name,
                          totalPaid: widget.invoice.paidAmount,
                          remainingAmount: widget.invoice.remainingAmount,
                        ),
                        const SizedBox(height: 24),
                        if (state.payments.isNotEmpty) ...[
                          _buildFilterSection(),
                          const SizedBox(height: 24),
                          if (filteredPayments.isEmpty)
                            Center(
                              child: Text(
                                'No payments found with selected filter',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            )
                          else
                            _buildPaymentTimeline(filteredPayments),
                        ] else
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.receipt,
                                  size: 64,
                                  color: Colors.grey[300],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No payments recorded yet',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter by Payment Method',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedMethodFilter == null,
                  onSelected: (selected) {
                    setState(() => _selectedMethodFilter = null);
                  },
                ),
                ...PaymentMethod.values.map((method) {
                  return FilterChip(
                    label: Text(method.displayName),
                    selected: _selectedMethodFilter == method,
                    onSelected: (selected) {
                      setState(() => _selectedMethodFilter = selected ? method : null);
                    },
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentTimeline(List<Payment> payments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Timeline',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          itemBuilder: (context, index) {
            return PaymentTimelineItem(
              payment: payments[index],
              isLast: index == payments.length - 1,
            );
          },
        ),
      ],
    );
  }
}
