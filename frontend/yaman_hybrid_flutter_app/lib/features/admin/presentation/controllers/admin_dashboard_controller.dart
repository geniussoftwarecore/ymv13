import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminDashboardMetrics {
  final int totalOrders;
  final int carsInWorkshop;
  final int readyForDelivery;
  final int delayedOrders;
  final int pendingInspections;
  final int activeEngineers;
  final int returns;
  final double todayRevenue;
  final double monthRevenue;
  final double totalRevenue;

  const AdminDashboardMetrics({
    this.totalOrders = 156,
    this.carsInWorkshop = 23,
    this.readyForDelivery = 12,
    this.delayedOrders = 8,
    this.pendingInspections = 15,
    this.activeEngineers = 8,
    this.returns = 3,
    this.todayRevenue = 12500,
    this.monthRevenue = 285750,
    this.totalRevenue = 1258950,
  });
}

abstract class AdminDashboardState {
  const AdminDashboardState();
}

class AdminDashboardLoading extends AdminDashboardState {
  const AdminDashboardLoading();
}

class AdminDashboardLoaded extends AdminDashboardState {
  final AdminDashboardMetrics metrics;

  const AdminDashboardLoaded(this.metrics);
}

class AdminDashboardError extends AdminDashboardState {
  final String message;

  const AdminDashboardError(this.message);
}

class AdminDashboardController extends StateNotifier<AdminDashboardState> {
  AdminDashboardController() : super(const AdminDashboardLoading()) {
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    state = const AdminDashboardLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      const metrics = AdminDashboardMetrics();
      state = AdminDashboardLoaded(metrics);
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
