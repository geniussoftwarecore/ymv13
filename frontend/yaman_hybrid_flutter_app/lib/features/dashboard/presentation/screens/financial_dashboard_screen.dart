import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/financial_dashboard_controller.dart';
import '../widgets/dashboard_filters.dart';
import '../widgets/engineer_performance_chart.dart';
import '../widgets/kpi_card.dart';
import '../widgets/outstanding_invoices_table.dart';
import '../widgets/payment_pie_chart.dart';
import '../widgets/recent_payments_table.dart';
import '../widgets/revenue_chart.dart';
import '../widgets/services_revenue_chart.dart';

class FinancialDashboardScreen extends ConsumerStatefulWidget {
  const FinancialDashboardScreen({super.key});

  @override
  ConsumerState<FinancialDashboardScreen> createState() =>
      _FinancialDashboardScreenState();
}

class _FinancialDashboardScreenState
    extends ConsumerState<FinancialDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(financialDashboardControllerProvider.notifier).fetchDashboard();
    });
  }

  void _handleApplyFilters(Map<String, String?> filters) {
    ref.read(financialDashboardControllerProvider.notifier).fetchDashboard(
          startDate: filters['startDate'],
          endDate: filters['endDate'],
          paymentMethod: filters['paymentMethod'],
          engineerId: filters['engineerId'],
          serviceType: filters['serviceType'],
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financialDashboardControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Dashboard'),
        elevation: 0,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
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
                        'Failed to load dashboard',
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
                          ref
                              .read(financialDashboardControllerProvider
                                  .notifier)
                              .fetchDashboard();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 12 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildKpiCards(context),
                        const SizedBox(height: 24),
                        DashboardFilters(
                          onApplyFilters: _handleApplyFilters,
                        ),
                        const SizedBox(height: 24),
                        _buildChartsRow(context, isMobile),
                        const SizedBox(height: 24),
                        RevenueChart(
                          data: state.dashboard?.revenueChart ?? [],
                        ),
                        const SizedBox(height: 24),
                        _buildSecondChartsRow(context, isMobile),
                        const SizedBox(height: 24),
                        RecentPaymentsTable(
                          payments: state.dashboard?.recentPayments ?? [],
                        ),
                        const SizedBox(height: 24),
                        OutstandingInvoicesTable(
                          invoices:
                              state.dashboard?.outstandingInvoices ?? [],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildKpiCards(BuildContext context) {
    final dashboard = ref.read(financialDashboardControllerProvider).dashboard;
    if (dashboard == null) return const SizedBox.shrink();

    final kpi = dashboard.kpiData;

    return KpiRow(
      items: [
        (
          title: 'Total Revenue',
          value: 'SAR ${kpi.totalRevenue.toStringAsFixed(0)}',
          icon: Icons.trending_up,
          color: Colors.green,
        ),
        (
          title: 'Total Invoices',
          value: '${kpi.totalInvoices}',
          icon: Icons.receipt,
          color: Colors.blue,
        ),
        (
          title: 'Paid Invoices',
          value: '${kpi.paidInvoices}',
          icon: Icons.check_circle,
          color: Colors.teal,
        ),
        (
          title: 'Unpaid/Partial',
          value: '${kpi.unpaidPartialInvoices}',
          icon: Icons.pending_actions,
          color: Colors.orange,
        ),
        (
          title: 'Remaining Balance',
          value: 'SAR ${kpi.remainingBalance.toStringAsFixed(0)}',
          icon: Icons.account_balance,
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildChartsRow(BuildContext context, bool isMobile) {
    final dashboard = ref.read(financialDashboardControllerProvider).dashboard;
    if (dashboard == null) return const SizedBox.shrink();

    if (isMobile) {
      return Column(
        children: [
          PaymentPieChart(
            data: dashboard.paymentDistribution,
          ),
          const SizedBox(height: 24),
          ServicesRevenueChart(
            data: dashboard.servicesRevenue,
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PaymentPieChart(
            data: dashboard.paymentDistribution,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: ServicesRevenueChart(
            data: dashboard.servicesRevenue,
          ),
        ),
      ],
    );
  }

  Widget _buildSecondChartsRow(BuildContext context, bool isMobile) {
    final dashboard = ref.read(financialDashboardControllerProvider).dashboard;
    if (dashboard == null) return const SizedBox.shrink();

    return EngineerPerformanceChart(
      data: dashboard.engineerPerformance,
    );
  }
}
