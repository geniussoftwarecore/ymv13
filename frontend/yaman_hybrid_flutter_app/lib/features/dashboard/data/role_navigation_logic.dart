import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/domain/models/user_role.dart';
import '../../../core/constants/app_routes.dart';

class RoleNavigationLogic {
  static const String _roleKey = 'selected_role';
  static const String _tokenKey = 'auth_access_token';
  final FlutterSecureStorage _storage;

  RoleNavigationLogic({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<UserRole?> getCurrentUserRole() async {
    try {
      final roleStr = await _storage.read(key: _roleKey);
      if (roleStr != null) {
        return UserRoleExtension.fromString(roleStr);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<String?> getCurrentUserName() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      if (token == null) return null;

      final tokenData = AuthTokenData.fromJWT(token);
      return tokenData.username;
    } catch (e) {
      return null;
    }
  }

  Future<bool> isUserAuthorized(String requiredRole) async {
    try {
      final currentRole = await getCurrentUserRole();
      if (currentRole == null) return false;

      return currentRole.value.toLowerCase() == requiredRole.toLowerCase();
    } catch (e) {
      return false;
    }
  }

  Future<bool> isTokenValid() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      if (token == null) return false;

      final tokenData = AuthTokenData.fromJWT(token);
      return !tokenData.isExpired;
    } catch (e) {
      return false;
    }
  }

  Future<bool> validateAndRefreshIfNeeded() async {
    try {
      final isValid = await isTokenValid();
      if (!isValid) {
        await _storage.delete(key: _tokenKey);
        await _storage.delete(key: _roleKey);
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  String getDashboardRouteForRole(UserRole role) {
    return switch (role) {
      UserRole.admin => AppRoutes.adminDashboard,
      UserRole.supervisor => AppRoutes.supervisorDashboard,
      UserRole.engineer => AppRoutes.engineerDashboard,
      UserRole.sales => AppRoutes.salesDashboard,
      UserRole.client => AppRoutes.customerDashboard,
    };
  }

  String getRoleBadgeText(UserRole role) {
    return switch (role) {
      UserRole.admin => 'مدير النظام',
      UserRole.supervisor => 'المشرف',
      UserRole.engineer => 'المهندس',
      UserRole.sales => 'المبيعات',
      UserRole.client => 'العميل',
    };
  }

  Color getRoleBadgeColor(UserRole role) {
    return switch (role) {
      UserRole.admin => const Color(0xFF8B5CF6),
      UserRole.supervisor => const Color(0xFF3B82F6),
      UserRole.engineer => const Color(0xFF10B981),
      UserRole.sales => const Color(0xFFF59E0B),
      UserRole.client => const Color(0xFF06B6D4),
    };
  }

  Color getRoleCardBorderColor(UserRole role) {
    return switch (role) {
      UserRole.admin => const Color(0xFF8B5CF6),
      UserRole.supervisor => const Color(0xFF3B82F6),
      UserRole.engineer => const Color(0xFF10B981),
      UserRole.sales => const Color(0xFFF59E0B),
      UserRole.client => const Color(0xFF06B6D4),
    };
  }

  IconData getRoleIcon(UserRole role) {
    return switch (role) {
      UserRole.admin => Icons.admin_panel_settings,
      UserRole.supervisor => Icons.supervised_user_circle,
      UserRole.engineer => Icons.engineering,
      UserRole.sales => Icons.trending_up,
      UserRole.client => Icons.person,
    };
  }

  List<String> getAllowedRoutes(UserRole role) {
    final baseRoutes = [AppRoutes.profile, AppRoutes.settings, AppRoutes.notifications];
    
    return switch (role) {
      UserRole.admin => [
        ...baseRoutes,
        AppRoutes.adminDashboard,
        AppRoutes.dashboard,
        AppRoutes.users,
        AppRoutes.services,
        AppRoutes.engineers,
        AppRoutes.workOrders,
        AppRoutes.inspections,
        AppRoutes.customers,
        AppRoutes.vehicles,
        AppRoutes.reports,
        AppRoutes.analytics,
      ],
      UserRole.supervisor => [
        ...baseRoutes,
        AppRoutes.supervisorDashboard,
        AppRoutes.workOrders,
        AppRoutes.inspections,
        AppRoutes.workOrdersSupervisor,
        AppRoutes.supervisorInspectionReview(''),
        AppRoutes.engineers,
      ],
      UserRole.engineer => [
        ...baseRoutes,
        AppRoutes.engineerDashboard,
        AppRoutes.tasks,
        AppRoutes.workOrders,
        AppRoutes.inspections,
        AppRoutes.inspectionStart,
        AppRoutes.inspectionServices(''),
        AppRoutes.servicesEditor(''),
        AppRoutes.engineerInspection,
        AppRoutes.engineerTaskExecution(''),
        AppRoutes.chatList,
      ],
      UserRole.sales => [
        ...baseRoutes,
        AppRoutes.salesDashboard,
        AppRoutes.salesHome,
        AppRoutes.salesQuotationCreate(''),
        AppRoutes.salesQuotationEdit(''),
        AppRoutes.readyDelivery(''),
        AppRoutes.deliveryConfirmation(''),
        AppRoutes.salesDelivery(''),
        AppRoutes.salesReview(''),
        AppRoutes.quotesCreate,
        AppRoutes.customers,
        AppRoutes.chatList,
      ],
      UserRole.client => [
        ...baseRoutes,
        AppRoutes.customerDashboard,
        AppRoutes.customerDashboard,
        AppRoutes.customerInvoice(''),
        AppRoutes.customerHistory,
        AppRoutes.customerChat(''),
        AppRoutes.chatList,
        AppRoutes.serviceHistory(''),
        AppRoutes.warranty,
      ],
    };
  }

  bool isRouteAllowed(UserRole role, String routePath) {
    final allowedRoutes = getAllowedRoutes(role);
    return allowedRoutes.any((allowedRoute) {
      if (allowedRoute.endsWith('*')) {
        return routePath.startsWith(allowedRoute.replaceAll('*', ''));
      }
      return routePath == allowedRoute || routePath.startsWith('$allowedRoute/');
    });
  }

  Future<bool> validateUserAccess(String requiredRole, String routePath) async {
    try {
      final currentRole = await getCurrentUserRole();
      if (currentRole == null) return false;

      final hasCorrectRole = currentRole.value.toLowerCase() == requiredRole.toLowerCase();
      if (!hasCorrectRole) return false;

      return isRouteAllowed(currentRole, routePath);
    } catch (e) {
      return false;
    }
  }

  Future<void> clearUserSession() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _roleKey);
    } catch (e) {
      rethrow;
    }
  }
}
