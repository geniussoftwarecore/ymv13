import 'package:equatable/equatable.dart';

class KpiData extends Equatable {
  final double totalRevenue;
  final int totalInvoices;
  final int paidInvoices;
  final int unpaidPartialInvoices;
  final double remainingBalance;

  const KpiData({
    required this.totalRevenue,
    required this.totalInvoices,
    required this.paidInvoices,
    required this.unpaidPartialInvoices,
    required this.remainingBalance,
  });

  @override
  List<Object?> get props => [
        totalRevenue,
        totalInvoices,
        paidInvoices,
        unpaidPartialInvoices,
        remainingBalance,
      ];
}

class RevenuePoint extends Equatable {
  final String date;
  final double amount;

  const RevenuePoint({required this.date, required this.amount});

  @override
  List<Object?> get props => [date, amount];
}

class PaymentMethodDistribution extends Equatable {
  final String method;
  final double amount;
  final int count;

  const PaymentMethodDistribution({
    required this.method,
    required this.amount,
    required this.count,
  });

  @override
  List<Object?> get props => [method, amount, count];
}

class ServiceRevenue extends Equatable {
  final String serviceName;
  final double amount;
  final int count;

  const ServiceRevenue({
    required this.serviceName,
    required this.amount,
    required this.count,
  });

  @override
  List<Object?> get props => [serviceName, amount, count];
}

class EngineerPerformance extends Equatable {
  final String engineerName;
  final double totalRevenue;
  final int jobsCompleted;

  const EngineerPerformance({
    required this.engineerName,
    required this.totalRevenue,
    required this.jobsCompleted,
  });

  @override
  List<Object?> get props => [engineerName, totalRevenue, jobsCompleted];
}

class RecentPayment extends Equatable {
  final String id;
  final String invoiceId;
  final double amount;
  final String method;
  final String customerName;
  final String recordedBy;
  final DateTime recordedAt;

  const RecentPayment({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.method,
    required this.customerName,
    required this.recordedBy,
    required this.recordedAt,
  });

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

class OutstandingInvoice extends Equatable {
  final String id;
  final String customerName;
  final double total;
  final double remaining;
  final DateTime lastUpdate;

  const OutstandingInvoice({
    required this.id,
    required this.customerName,
    required this.total,
    required this.remaining,
    required this.lastUpdate,
  });

  @override
  List<Object?> get props => [id, customerName, total, remaining, lastUpdate];
}

class FinancialDashboard extends Equatable {
  final KpiData kpiData;
  final List<RevenuePoint> revenueChart;
  final List<PaymentMethodDistribution> paymentDistribution;
  final List<ServiceRevenue> servicesRevenue;
  final List<EngineerPerformance> engineerPerformance;
  final List<RecentPayment> recentPayments;
  final List<OutstandingInvoice> outstandingInvoices;

  const FinancialDashboard({
    required this.kpiData,
    required this.revenueChart,
    required this.paymentDistribution,
    required this.servicesRevenue,
    required this.engineerPerformance,
    required this.recentPayments,
    required this.outstandingInvoices,
  });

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
