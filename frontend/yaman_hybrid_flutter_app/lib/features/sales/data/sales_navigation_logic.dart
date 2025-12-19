import '../../auth/domain/models/user_role.dart';
import '../../dashboard/data/role_navigation_logic.dart';
import '../../../core/constants/app_routes.dart';

class SalesNavigationLogic {
  final RoleNavigationLogic _roleNavigation;

  SalesNavigationLogic({
    RoleNavigationLogic? roleNavigation,
  }) : _roleNavigation = roleNavigation ?? RoleNavigationLogic();

  Future<bool> isSalesRole() async {
    try {
      final currentRole = await _roleNavigation.getCurrentUserRole();
      return currentRole == UserRole.sales;
    } catch (e) {
      return false;
    }
  }

  Future<bool> canAccessSalesDashboard() async {
    try {
      final isValid = await _roleNavigation.isTokenValid();
      if (!isValid) return false;

      final isSales = await isSalesRole();
      return isSales;
    } catch (e) {
      return false;
    }
  }

  Future<bool> canCreateQuotation() async {
    return canAccessSalesDashboard();
  }

  Future<bool> canEditQuotation() async {
    return canAccessSalesDashboard();
  }

  Future<bool> canDeliverVehicle() async {
    return canAccessSalesDashboard();
  }

  Future<bool> canAccessRestrictedScreens() async {
    try {
      final currentRole = await _roleNavigation.getCurrentUserRole();
      if (currentRole == null) return false;

      final restrictedRoles = [
        UserRole.admin,
        UserRole.supervisor,
        UserRole.engineer,
      ];

      return !restrictedRoles.contains(currentRole);
    } catch (e) {
      return false;
    }
  }

  List<String> getAllowedSalesRoutes() {
    return [
      '/dashboard/sales',
      '/sales/home',
      '/sales/quotation/create/:id',
      '/sales/quotation/edit/:id',
      '/sales/ready-delivery/:id',
      '/sales/delivery-confirmation/:id',
      '/sales/delivery/:id',
      '/sales/review/:inspectionId',
      '/quotes/create',
      '/profile',
      '/settings',
      '/notifications',
      '/chat',
      '/customers',
    ];
  }

  List<String> getRestrictedRoutes() {
    return [
      AppRoutes.adminDashboard,
      AppRoutes.supervisorDashboard,
      AppRoutes.engineerDashboard,
      AppRoutes.reports,
      AppRoutes.analytics,
      AppRoutes.users,
      AppRoutes.services,
      AppRoutes.engineers,
      AppRoutes.workOrdersSupervisor,
      AppRoutes.finalInspection(''),
    ];
  }

  bool isRouteAllowedForSales(String routePath) {
    final allowedRoutes = getAllowedSalesRoutes();
    final restrictedRoutes = getRestrictedRoutes();

    if (restrictedRoutes.any((restricted) {
      if (restricted.endsWith(':id')) {
        return routePath.startsWith(restricted.replaceAll(':id', ''));
      }
      return routePath == restricted || routePath.startsWith('$restricted/');
    })) {
      return false;
    }

    return allowedRoutes.any((allowed) {
      if (allowed.contains(':id')) {
        final basePath = allowed.replaceAll('/:id', '');
        return routePath.startsWith(basePath);
      }
      return routePath == allowed || routePath.startsWith('$allowed/');
    });
  }

  Future<String?> getSalesUserName() async {
    try {
      final isSales = await isSalesRole();
      if (!isSales) return null;

      return await _roleNavigation.getCurrentUserName();
    } catch (e) {
      return null;
    }
  }
}
