import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_routes.dart';

class RouteGuard {
  static const List<String> _validRoutes = [
    AppRoutes.splash,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.otpVerification,
    AppRoutes.roleSelection,
    AppRoutes.home,
    AppRoutes.adminDashboard,
    AppRoutes.dashboard,
    AppRoutes.salesDashboard,
    AppRoutes.financialDashboard,
    AppRoutes.engineerDashboard,
    AppRoutes.supervisorDashboard,
    AppRoutes.customerDashboard,
    AppRoutes.workOrders,
    AppRoutes.workOrdersNew,
    AppRoutes.workOrdersTasks,
    AppRoutes.workOrdersSupervisor,
    AppRoutes.workOrdersDelivery,
    AppRoutes.workOrdersHome,
    AppRoutes.tasks,
    AppRoutes.inspections,
    AppRoutes.inspectionNew,
    AppRoutes.inspectionInitial,
    AppRoutes.inspectionStart,
    AppRoutes.engineerInspection,
    '/inspections/:id/deal',
    AppRoutes.quotesCreate,
    AppRoutes.quotesSign,
    AppRoutes.customers,
    AppRoutes.customerNew,
    AppRoutes.customerHome,
    AppRoutes.vehicles,
    AppRoutes.vehicleNew,
    AppRoutes.chatList,
    AppRoutes.chatEnhanced,
    AppRoutes.reports,
    AppRoutes.reportsEnhanced,
    AppRoutes.settings,
    AppRoutes.services,
    AppRoutes.engineers,
    AppRoutes.sales,
    AppRoutes.salesHome,
    AppRoutes.qualityCheck,
    AppRoutes.workOrderAdvanced,
    AppRoutes.aiAssistant,
    AppRoutes.inventory,
    AppRoutes.warranty,
    AppRoutes.notifications,
    AppRoutes.analytics,
    AppRoutes.profile,
    AppRoutes.users,
    AppRoutes.unauthorized,
  ];

  static bool isValidRoute(String route) {
    if (_validRoutes.contains(route)) {
      return true;
    }

    for (final validRoute in _validRoutes) {
      if (route.startsWith(validRoute)) {
        return true;
      }
    }

    return false;
  }

  static bool canNavigate(BuildContext? context, String route) {
    return isValidRoute(route);
  }

  static void navigateIfValid(BuildContext context, String route) {
    if (isValidRoute(route)) {
      context.go(route);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('المسار "$route" غير متاح حاليًا')),
      );
    }
  }
}
