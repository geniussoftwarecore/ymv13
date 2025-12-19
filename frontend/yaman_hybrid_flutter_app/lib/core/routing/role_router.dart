import '../constants/app_routes.dart';

class RoleRouter {
  static const Map<String, String> _roleDashboardMap = {
    'admin': AppRoutes.adminDashboard,
    'supervisor': AppRoutes.supervisorDashboard,
    'engineer': AppRoutes.engineerDashboard,
    'sales': AppRoutes.salesDashboard,
    'client': AppRoutes.customerDashboard,
    'customer': AppRoutes.customerDashboard,
  };

  static String resolveDashboardByRole(String? role) {
    if (role == null || role.isEmpty) {
      return AppRoutes.login;
    }

    final lowerRole = role.toLowerCase().trim();
    return _roleDashboardMap[lowerRole] ?? AppRoutes.login;
  }

  static bool isValidRole(String? role) {
    if (role == null || role.isEmpty) return false;
    return _roleDashboardMap.containsKey(role.toLowerCase().trim());
  }

  static List<String> getAllRoles() => _roleDashboardMap.keys.toList();

  static bool isMultiRoleString(String roleString) {
    if (roleString.isEmpty) return false;
    return roleString.contains(',');
  }

  static List<String> parseMultipleRoles(String roleString) {
    return roleString.split(',').map((r) => r.trim()).toList();
  }
}
