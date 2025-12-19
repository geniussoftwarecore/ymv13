import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../data/role_navigation_logic.dart';
import '../pages/dashboard_admin.dart';
import '../pages/dashboard_supervisor.dart';
import '../pages/dashboard_engineer.dart';
import '../pages/dashboard_sales.dart';
import '../pages/dashboard_customer.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late RoleNavigationLogic _roleNavigation;

  @override
  void initState() {
    super.initState();
    _roleNavigation = RoleNavigationLogic();
    _validateAndRoute();
  }

  Future<void> _validateAndRoute() async {
    final isValid = await _roleNavigation.validateAndRefreshIfNeeded();
    if (!isValid && mounted) {
      context.go('/login');
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider) as dynamic;

    return Directionality(
      textDirection: locale.textDirection,
      child: FutureBuilder(
        future: _roleNavigation.getCurrentUserRole(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              appBar: AppBar(title: const Text('جاري التحميل')),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.go('/login');
            });
            return Scaffold(
              appBar: AppBar(title: const Text('خطأ')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text('يتطلب تسجيل دخول'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('العودة للدخول'),
                    ),
                  ],
                ),
              ),
            );
          }

          final userRole = snapshot.data!;

          return switch (userRole.toString().split('.').last.toLowerCase()) {
            'admin' => const DashboardAdminPage(),
            'supervisor' => const DashboardSupervisorPage(),
            'engineer' => const DashboardEngineerPage(),
            'sales' => const DashboardSalesPage(),
            'client' => const DashboardCustomerPage(),
            _ => Scaffold(
              appBar: AppBar(title: const Text('خطأ')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text('دور المستخدم غير معروف'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('العودة للدخول'),
                    ),
                  ],
                ),
              ),
            ),
          };
        },
      ),
    );
  }
}
