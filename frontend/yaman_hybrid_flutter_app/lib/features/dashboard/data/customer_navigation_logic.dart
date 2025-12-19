import '../../auth/domain/models/user_role.dart';
import 'role_navigation_logic.dart';
import '../../../core/constants/app_routes.dart';

class CustomerNavigationLogic {
  final RoleNavigationLogic _roleNavigation;

  CustomerNavigationLogic({
    RoleNavigationLogic? roleNavigation,
  })  : _roleNavigation = roleNavigation ?? RoleNavigationLogic();

  Future<bool> isCustomerRole() async {
    try {
      final currentRole = await _roleNavigation.getCurrentUserRole();
      return currentRole == UserRole.client;
    } catch (e) {
      return false;
    }
  }

  Future<bool> canAccessCustomerDashboard() async {
    try {
      final isValid = await _roleNavigation.isTokenValid();
      if (!isValid) return false;

      final isCustomer = await isCustomerRole();
      return isCustomer;
    } catch (e) {
      return false;
    }
  }

  Future<bool> canViewOrderStatus() async {
    return canAccessCustomerDashboard();
  }

  Future<bool> canViewInvoice() async {
    return canAccessCustomerDashboard();
  }

  Future<bool> canChatWithSales() async {
    return canAccessCustomerDashboard();
  }

  Future<bool> canViewServiceHistory() async {
    return canAccessCustomerDashboard();
  }

  Future<bool> canApproveQuotation() async {
    return canAccessCustomerDashboard();
  }

  Future<bool> canConfirmDelivery() async {
    return canAccessCustomerDashboard();
  }

  List<String> getAllowedCustomerRoutes() {
    return [
      '/dashboard/customer',
      '/customer/invoice/:id',
      '/customer/history',
      '/customer/chat/:id',
      '/profile',
      '/settings',
      '/notifications',
    ];
  }

  List<String> getRestrictedRoutes() {
    return [
      AppRoutes.adminDashboard,
      AppRoutes.supervisorDashboard,
      AppRoutes.engineerDashboard,
      AppRoutes.salesDashboard,
      AppRoutes.reports,
      AppRoutes.analytics,
      AppRoutes.users,
      AppRoutes.services,
      AppRoutes.engineers,
      AppRoutes.workOrders,
      AppRoutes.inspections,
      AppRoutes.sales,
      AppRoutes.workOrdersSupervisor,
      AppRoutes.finalInspection(''),
    ];
  }

  bool isRouteAllowedForCustomer(String routePath) {
    final allowedRoutes = getAllowedCustomerRoutes();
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

  Future<String?> getCustomerUserName() async {
    try {
      final isCustomer = await isCustomerRole();
      if (!isCustomer) return null;

      return await _roleNavigation.getCurrentUserName();
    } catch (e) {
      return null;
    }
  }
}
