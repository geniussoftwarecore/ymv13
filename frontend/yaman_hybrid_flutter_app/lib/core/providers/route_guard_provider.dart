import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/models/user_role.dart';
import '../../features/auth/presentation/providers/role_provider.dart';
import '../constants/app_routes.dart';

final routeGuardProvider = Provider<RouteGuard>((ref) {
  return RouteGuard(ref);
});

class RouteGuard {
  final Ref _ref;

  RouteGuard(this._ref);

  bool canAccessProtectedRoute() {
    final selectedRole = _ref.read(roleProvider);
    return selectedRole != null;
  }

  bool canAccessRoute(String path, UserRole? selectedRole) {
    const publicPaths = [
      '/login',
      '/register',
      '/otp-verification',
      '/role-selection',
      '/unauthorized',
    ];

    if (publicPaths.contains(path)) {
      return true;
    }

    if (selectedRole == null) {
      return false;
    }

    final adminPaths = [AppRoutes.adminDashboard, AppRoutes.users, AppRoutes.analytics, AppRoutes.settings];
    final supervisorPaths = [AppRoutes.supervisorDashboard, AppRoutes.workOrdersSupervisor];
    final engineerPaths = [AppRoutes.engineerDashboard, AppRoutes.tasks, AppRoutes.inspections];
    final salesPaths = [AppRoutes.salesDashboard, AppRoutes.quotesCreate];
    final clientPaths = [AppRoutes.customerDashboard];

    switch (selectedRole) {
      case UserRole.admin:
        return true;
      case UserRole.supervisor:
        return supervisorPaths.any((p) => path.startsWith(p)) ||
            !adminPaths.any((p) => path.startsWith(p));
      case UserRole.engineer:
        return engineerPaths.any((p) => path.startsWith(p)) ||
            path.startsWith('/dashboard/engineer');
      case UserRole.sales:
        return salesPaths.any((p) => path.startsWith(p)) ||
            path.startsWith('/dashboard/sales');
      case UserRole.client:
        return clientPaths.any((p) => path.startsWith(p)) ||
            path.startsWith('/dashboard/customer');
    }
  }

  String? getRedirectPath(UserRole role) {
    switch (role) {
      case UserRole.client:
        return AppRoutes.customerDashboard;
      case UserRole.sales:
        return AppRoutes.salesDashboard;
      case UserRole.engineer:
        return AppRoutes.engineerDashboard;
      case UserRole.supervisor:
        return AppRoutes.supervisorDashboard;
      case UserRole.admin:
        return AppRoutes.adminDashboard;
    }
  }
}
