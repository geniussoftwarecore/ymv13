import '../entities/financial_dashboard_entity.dart';

abstract class FinancialDashboardRepository {
  Future<FinancialDashboard> getFinancialDashboard({
    String? startDate,
    String? endDate,
    String? paymentMethod,
    String? engineerId,
    String? serviceType,
  });
}
