import '../entities/financial_dashboard_entity.dart';
import '../repositories/financial_dashboard_repository.dart';

class GetFinancialDashboard {
  final FinancialDashboardRepository repository;

  GetFinancialDashboard(this.repository);

  Future<FinancialDashboard> call({
    String? startDate,
    String? endDate,
    String? paymentMethod,
    String? engineerId,
    String? serviceType,
  }) async {
    return repository.getFinancialDashboard(
      startDate: startDate,
      endDate: endDate,
      paymentMethod: paymentMethod,
      engineerId: engineerId,
      serviceType: serviceType,
    );
  }
}
