import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_dashboard_state.dart';

class AdminDashboardController extends StateNotifier<AdminDashboardState> {
  AdminDashboardController() : super(const AdminDashboardInitial()) {
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    state = const AdminDashboardLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      state = AdminDashboardLoaded(
        metrics: {
          'todayRevenue': 12500.0,
          'monthRevenue': 285750.0,
          'totalRevenue': 1258950.0,
        },
        monitoring: {
          'carsInWorkshop': 23,
          'readyForDelivery': 12,
          'delayedOrders': 8,
          'pendingInspections': 15,
          'activeEngineers': 8,
          'returns': 3,
          'totalOrders': 156,
        },
      );
    } catch (e) {
      state = AdminDashboardError('فشل تحميل لوحة التحكم: $e');
    }
  }

  Future<void> refresh() async {
    await loadDashboard();
  }

  void retry() {
    loadDashboard();
  }
}

final adminDashboardProvider =
    StateNotifierProvider<AdminDashboardController, AdminDashboardState>((ref) {
  return AdminDashboardController();
});
