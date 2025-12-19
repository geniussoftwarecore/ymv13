import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/financial_dashboard_remote_datasource.dart';
import '../../data/repositories/financial_dashboard_repository_impl.dart';
import '../../domain/entities/financial_dashboard_entity.dart';
import '../../domain/repositories/financial_dashboard_repository.dart';
import '../../domain/usecases/get_financial_dashboard.dart';

class FinancialDashboardControllerState {
  final bool isLoading;
  final String? error;
  final FinancialDashboard? dashboard;

  FinancialDashboardControllerState({
    this.isLoading = false,
    this.error,
    this.dashboard,
  });

  FinancialDashboardControllerState copyWith({
    bool? isLoading,
    String? error,
    FinancialDashboard? dashboard,
  }) {
    return FinancialDashboardControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      dashboard: dashboard ?? this.dashboard,
    );
  }
}

class FinancialDashboardController
    extends StateNotifier<FinancialDashboardControllerState> {
  final GetFinancialDashboard _getFinancialDashboardUseCase;

  FinancialDashboardController({
    GetFinancialDashboard? getFinancialDashboardUseCase,
  })  : _getFinancialDashboardUseCase = getFinancialDashboardUseCase ??
            GetFinancialDashboard(
              FinancialDashboardRepositoryImpl(
                remoteDataSource: FinancialDashboardRemoteDataSourceImpl(),
              ),
            ),
        super(FinancialDashboardControllerState());

  Future<void> fetchDashboard({
    String? startDate,
    String? endDate,
    String? paymentMethod,
    String? engineerId,
    String? serviceType,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dashboard = await _getFinancialDashboardUseCase(
        startDate: startDate,
        endDate: endDate,
        paymentMethod: paymentMethod,
        engineerId: engineerId,
        serviceType: serviceType,
      );
      state = state.copyWith(
        isLoading: false,
        dashboard: dashboard,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = FinancialDashboardControllerState();
  }
}

final financialDashboardRemoteDataSourceProvider =
    Provider<FinancialDashboardRemoteDataSource>(
  (ref) => FinancialDashboardRemoteDataSourceImpl(),
);

final financialDashboardRepositoryProvider =
    Provider<FinancialDashboardRepository>(
  (ref) {
    final dataSource = ref.watch(financialDashboardRemoteDataSourceProvider);
    return FinancialDashboardRepositoryImpl(remoteDataSource: dataSource);
  },
);

final financialDashboardControllerProvider = StateNotifierProvider<
    FinancialDashboardController,
    FinancialDashboardControllerState>(
  (ref) {
    return FinancialDashboardController();
  },
);
