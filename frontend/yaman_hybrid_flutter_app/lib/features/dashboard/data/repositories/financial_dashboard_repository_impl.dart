import '../../domain/entities/financial_dashboard_entity.dart';
import '../../domain/repositories/financial_dashboard_repository.dart';
import '../datasources/financial_dashboard_remote_datasource.dart';

class FinancialDashboardRepositoryImpl implements FinancialDashboardRepository {
  final FinancialDashboardRemoteDataSource remoteDataSource;

  FinancialDashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<FinancialDashboard> getFinancialDashboard({
    String? startDate,
    String? endDate,
    String? paymentMethod,
    String? engineerId,
    String? serviceType,
  }) async {
    final model = await remoteDataSource.getFinancialDashboard(
      startDate: startDate,
      endDate: endDate,
      paymentMethod: paymentMethod,
      engineerId: engineerId,
      serviceType: serviceType,
    );
    return model.toEntity();
  }
}
