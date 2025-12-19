import 'package:equatable/equatable.dart';
import '../../domain/entities/financial_dashboard_entity.dart';

class KpiDataModel extends Equatable {
  final double totalRevenue;
  final int totalInvoices;
  final int paidInvoices;
  final int unpaidPartialInvoices;
  final double remainingBalance;

  const KpiDataModel({
    required this.totalRevenue,
    required this.totalInvoices,
    required this.paidInvoices,
    required this.unpaidPartialInvoices,
    required this.remainingBalance,
  });

  KpiData toEntity() {
    return KpiData(
      totalRevenue: totalRevenue,
      totalInvoices: totalInvoices,
      paidInvoices: paidInvoices,
      unpaidPartialInvoices: unpaidPartialInvoices,
      remainingBalance: remainingBalance,
    );
  }

  factory KpiDataModel.fromJson(Map<String, dynamic> json) {
    return KpiDataModel(
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      totalInvoices: json['total_invoices'] as int? ?? 0,
      paidInvoices: json['paid_invoices'] as int? ?? 0,
      unpaidPartialInvoices: json['unpaid_partial_invoices'] as int? ?? 0,
      remainingBalance: (json['remaining_balance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [
        totalRevenue,
        totalInvoices,
        paidInvoices,
        unpaidPartialInvoices,
        remainingBalance,
      ];
}

class RevenuePointModel extends Equatable {
  final String date;
  final double amount;

  const RevenuePointModel({required this.date, required this.amount});

  RevenuePoint toEntity() {
    return RevenuePoint(date: date, amount: amount);
  }

  factory RevenuePointModel.fromJson(Map<String, dynamic> json) {
    return RevenuePointModel(
      date: json['date'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [date, amount];
}

class PaymentMethodDistributionModel extends Equatable {
  final String method;
  final double amount;
  final int count;

  const PaymentMethodDistributionModel({
    required this.method,
    required this.amount,
    required this.count,
  });

  PaymentMethodDistribution toEntity() {
    return PaymentMethodDistribution(
      method: method,
      amount: amount,
      count: count,
    );
  }

  factory PaymentMethodDistributionModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodDistributionModel(
      method: json['method'] as String? ?? 'Unknown',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      count: json['count'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [method, amount, count];
}

class ServiceRevenueModel extends Equatable {
  final String serviceName;
  final double amount;
  final int count;

  const ServiceRevenueModel({
    required this.serviceName,
    required this.amount,
    required this.count,
  });

  ServiceRevenue toEntity() {
    return ServiceRevenue(
      serviceName: serviceName,
      amount: amount,
      count: count,
    );
  }

  factory ServiceRevenueModel.fromJson(Map<String, dynamic> json) {
    return ServiceRevenueModel(
      serviceName: json['service_name'] as String? ?? 'Unknown',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      count: json['count'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [serviceName, amount, count];
}

class EngineerPerformanceModel extends Equatable {
  final String engineerName;
  final double totalRevenue;
  final int jobsCompleted;

  const EngineerPerformanceModel({
    required this.engineerName,
    required this.totalRevenue,
    required this.jobsCompleted,
  });

  EngineerPerformance toEntity() {
    return EngineerPerformance(
      engineerName: engineerName,
      totalRevenue: totalRevenue,
      jobsCompleted: jobsCompleted,
    );
  }

  factory EngineerPerformanceModel.fromJson(Map<String, dynamic> json) {
    return EngineerPerformanceModel(
      engineerName: json['engineer_name'] as String? ?? 'Unknown',
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      jobsCompleted: json['jobs_completed'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [engineerName, totalRevenue, jobsCompleted];
}

class RecentPaymentModel extends Equatable {
  final String id;
  final String invoiceId;
  final double amount;
  final String method;
  final String customerName;
  final String recordedBy;
  final DateTime recordedAt;

  const RecentPaymentModel({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.method,
    required this.customerName,
    required this.recordedBy,
    required this.recordedAt,
  });

  RecentPayment toEntity() {
    return RecentPayment(
      id: id,
      invoiceId: invoiceId,
      amount: amount,
      method: method,
      customerName: customerName,
      recordedBy: recordedBy,
      recordedAt: recordedAt,
    );
  }

  factory RecentPaymentModel.fromJson(Map<String, dynamic> json) {
    return RecentPaymentModel(
      id: json['id'] as String? ?? '',
      invoiceId: json['invoice_id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: json['method'] as String? ?? 'Unknown',
      customerName: json['customer_name'] as String? ?? 'Unknown',
      recordedBy: json['recorded_by'] as String? ?? 'Unknown',
      recordedAt: json['recorded_at'] != null
          ? DateTime.parse(json['recorded_at'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        invoiceId,
        amount,
        method,
        customerName,
        recordedBy,
        recordedAt,
      ];
}

class OutstandingInvoiceModel extends Equatable {
  final String id;
  final String customerName;
  final double total;
  final double remaining;
  final DateTime lastUpdate;

  const OutstandingInvoiceModel({
    required this.id,
    required this.customerName,
    required this.total,
    required this.remaining,
    required this.lastUpdate,
  });

  OutstandingInvoice toEntity() {
    return OutstandingInvoice(
      id: id,
      customerName: customerName,
      total: total,
      remaining: remaining,
      lastUpdate: lastUpdate,
    );
  }

  factory OutstandingInvoiceModel.fromJson(Map<String, dynamic> json) {
    return OutstandingInvoiceModel(
      id: json['id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? 'Unknown',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      remaining: (json['remaining'] as num?)?.toDouble() ?? 0.0,
      lastUpdate: json['last_update'] != null
          ? DateTime.parse(json['last_update'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, customerName, total, remaining, lastUpdate];
}

class FinancialDashboardModel extends Equatable {
  final KpiDataModel kpiData;
  final List<RevenuePointModel> revenueChart;
  final List<PaymentMethodDistributionModel> paymentDistribution;
  final List<ServiceRevenueModel> servicesRevenue;
  final List<EngineerPerformanceModel> engineerPerformance;
  final List<RecentPaymentModel> recentPayments;
  final List<OutstandingInvoiceModel> outstandingInvoices;

  const FinancialDashboardModel({
    required this.kpiData,
    required this.revenueChart,
    required this.paymentDistribution,
    required this.servicesRevenue,
    required this.engineerPerformance,
    required this.recentPayments,
    required this.outstandingInvoices,
  });

  FinancialDashboard toEntity() {
    return FinancialDashboard(
      kpiData: kpiData.toEntity(),
      revenueChart: revenueChart.map((e) => e.toEntity()).toList(),
      paymentDistribution:
          paymentDistribution.map((e) => e.toEntity()).toList(),
      servicesRevenue: servicesRevenue.map((e) => e.toEntity()).toList(),
      engineerPerformance:
          engineerPerformance.map((e) => e.toEntity()).toList(),
      recentPayments: recentPayments.map((e) => e.toEntity()).toList(),
      outstandingInvoices:
          outstandingInvoices.map((e) => e.toEntity()).toList(),
    );
  }

  factory FinancialDashboardModel.fromJson(Map<String, dynamic> json) {
    return FinancialDashboardModel(
      kpiData: KpiDataModel.fromJson(json['kpi_data'] as Map<String, dynamic>? ?? {}),
      revenueChart: (json['revenue_chart'] as List?)
              ?.map((e) => RevenuePointModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      paymentDistribution: (json['payment_distribution'] as List?)
              ?.map((e) => PaymentMethodDistributionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      servicesRevenue: (json['services_revenue'] as List?)
              ?.map((e) => ServiceRevenueModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      engineerPerformance: (json['engineer_performance'] as List?)
              ?.map((e) => EngineerPerformanceModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      recentPayments: (json['recent_payments'] as List?)
              ?.map((e) => RecentPaymentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      outstandingInvoices: (json['outstanding_invoices'] as List?)
              ?.map((e) => OutstandingInvoiceModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [
        kpiData,
        revenueChart,
        paymentDistribution,
        servicesRevenue,
        engineerPerformance,
        recentPayments,
        outstandingInvoices,
      ];
}
