import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yaman_hybrid_flutter_app/core/navigation/route_guard.dart';
import 'package:yaman_hybrid_flutter_app/core/providers/locale_provider.dart';
import 'package:yaman_hybrid_flutter_app/shared/widgets/language_toggle_button.dart';
import '../../dashboard/application/admin_dashboard_controller.dart';
import '../../dashboard/application/admin_dashboard_state.dart';
import '../widgets/admin_dashboard_widgets.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final dashboardState = ref.watch(adminDashboardProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: PopScope(
        canPop: false,
        child: Scaffold(
          appBar: _buildAppBar(context),
          drawer: _buildAdminDrawer(context),
          body: RefreshIndicator(
            onRefresh: () async {
              await ref.read(adminDashboardProvider.notifier).refresh();
            },
            child: _buildBody(context, dashboardState, ref),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('لوحة التحكم الإدارية'),
      centerTitle: true,
      elevation: 2,
      actions: [
        const LanguageToggleButton(showText: false),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => context.go('/notifications'),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.account_circle_outlined),
          onSelected: (value) {
            switch (value) {
              case 'profile':
                context.go('/profile');
                break;
              case 'settings':
                context.go('/settings');
                break;
              case 'logout':
                context.go('/login');
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: Text('الملف الشخصي'),
            ),
            const PopupMenuItem(
              value: 'settings',
              child: Text('الإعدادات'),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: Text('تسجيل الخروج'),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildAdminDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'مدير النظام',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'نظام إدارة الورش',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          AdminDrawerItem(
            title: 'لوحة التحكم',
            icon: Icons.dashboard,
            route: '/admin-dashboard',
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'العمليات',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          AdminDrawerItem(
            title: 'فحوصات المركبات',
            icon: Icons.search,
            route: '/inspections',
          ),
          AdminDrawerItem(
            title: 'أوامر العمل',
            icon: Icons.work,
            route: '/work-orders',
          ),
          AdminDrawerItem(
            title: 'المهام',
            icon: Icons.assignment,
            route: '/tasks',
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'المموارد',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          AdminDrawerItem(
            title: 'المركبات',
            icon: Icons.directions_car,
            route: '/vehicles',
          ),
          AdminDrawerItem(
            title: 'العملاء',
            icon: Icons.people,
            route: '/customers',
          ),
          AdminDrawerItem(
            title: 'المهندسين',
            icon: Icons.engineering,
            route: '/engineers',
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'التقارير والتحليلات',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          AdminDrawerItem(
            title: 'التقارير',
            icon: Icons.bar_chart,
            route: '/reports',
          ),
          AdminDrawerItem(
            title: 'التحليلات',
            icon: Icons.analytics,
            route: '/analytics',
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'الإعدادات',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          AdminDrawerItem(
            title: 'الإعدادات',
            icon: Icons.settings,
            route: '/settings',
          ),
          AdminDrawerItem(
            title: 'إدارة المستخدمين',
            icon: Icons.manage_accounts,
            route: '/users',
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AdminDashboardState state,
    WidgetRef ref,
  ) {
    if (state is AdminDashboardLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    } else if (state is AdminDashboardError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(adminDashboardProvider.notifier).retry();
              },
              child: const Text('إعادة محاولة'),
            ),
          ],
        ),
      );
    } else if (state is AdminDashboardLoaded) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeSection(context),
            const SizedBox(height: 16),
            _buildMetricsSection(context, state),
            const SizedBox(height: 16),
            _buildMonitoringSection(context, state),
            const SizedBox(height: 16),
            _buildApplicationSectionsGrid(context),
            const SizedBox(height: 16),
            _buildAdminToolsSection(context),
            const SizedBox(height: 12),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(
                Icons.admin_panel_settings,
                size: 30,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً مدير النظام',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'أنت على المنصة الرئيسية للتحكم الكامل بالنظام',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsSection(
    BuildContext context,
    AdminDashboardLoaded state,
  ) {
    const metricsData = [
      ('الإيرادات اليوم', 'todayRevenue', Icons.today, 0xFF3B82F6),
      ('الإيرادات الشهر', 'monthRevenue', Icons.calendar_month, 0xFF10B981),
      (
        'الإيرادات الكلي',
        'totalRevenue',
        Icons.trending_up,
        0xFF06B6D4
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المؤشرات المالية الرئيسية',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 900 ? 3 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: metricsData.length,
              itemBuilder: (context, index) {
                final (title, field, icon, color) = metricsData[index];
                final value = _getMetricValue(state.metrics, field);
                return AdminMetricCard(
                  title: title,
                  value: value,
                  icon: icon,
                  color: Color(color),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildMonitoringSection(
    BuildContext context,
    AdminDashboardLoaded state,
  ) {
    final monitoring = state.monitoring;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مراقبة النظام',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        AdminMonitoringCard(
          title: 'السيارات داخل الورشة الآن',
          count: (monitoring['carsInWorkshop'] ?? 0).toString(),
          color: const Color(0xFF3B82F6),
        ),
        const SizedBox(height: 12),
        AdminMonitoringCard(
          title: 'السيارات جاهزة للتسليم',
          count: (monitoring['readyForDelivery'] ?? 0).toString(),
          color: const Color(0xFF10B981),
        ),
        const SizedBox(height: 12),
        AdminMonitoringCard(
          title: 'أوامر العمل المتأخرة',
          count: (monitoring['delayedOrders'] ?? 0).toString(),
          color: const Color(0xFFEF4444),
        ),
        const SizedBox(height: 12),
        AdminMonitoringCard(
          title: 'الفحوصات المعلقة',
          count: (monitoring['pendingInspections'] ?? 0).toString(),
          color: const Color(0xFFF59E0B),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AdminMonitoringCard(
                title: 'المهندسين النشطين',
                count: (monitoring['activeEngineers'] ?? 0).toString(),
                color: const Color(0xFF8B5CF6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AdminMonitoringCard(
                title: 'سيارات Return',
                count: (monitoring['returns'] ?? 0).toString(),
                color: const Color(0xFF06B6D4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApplicationSectionsGrid(BuildContext context) {
    const sections = [
      ('الفحوصات', Icons.search, '/inspections', 0xFF3B82F6),
      ('أوامر العمل', Icons.work_outline, '/work-orders', 0xFF10B981),
      ('المهام', Icons.assignment, '/tasks', 0xFF8B5CF6),
      ('الفحص النهائي', Icons.verified_user, '/quality-check', 0xFFEF4444),
      (
        'المبيعات و العروض',
        Icons.local_offer,
        '/sales/home',
        0xFFF59E0B
      ),
      ('المركبات', Icons.directions_car, '/vehicles', 0xFF06B6D4),
      ('العملاء', Icons.people, '/customers', 0xFF1E40AF),
      ('المهندسين', Icons.engineering, '/engineers', 0xFF7C3AED),
      (
        'المشرفين',
        Icons.supervisor_account,
        '/work-orders/supervisor',
        0xFF059669
      ),
      ('الفواتير', Icons.receipt, '/invoice/1', 0xFFDC2626),
      ('التقارير', Icons.bar_chart, '/reports', 0xFF14B8A6),
      ('المحادثات', Icons.chat_bubble_outline, '/chat', 0xFF0891B2),
      ('الذكاء الاصطناعي', Icons.smart_toy, '/ai-assistant', 0xFF6366F1),
      ('التحليلات', Icons.analytics, '/analytics', 0xFF84CC16),
      ('الإشعارات', Icons.notifications, '/notifications', 0xFFF59E0B),
      ('سجل الخدمات', Icons.history, '/service-history?vehicleId=1', 0xFF8B5CF6),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الأقسام الرئيسية',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 900
                ? 4
                : constraints.maxWidth > 600
                    ? 3
                    : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                final (title, icon, route, color) = sections[index];
                final isValid = RouteGuard.canNavigate(context, route);
                return AdminSectionCard(
                  title: title,
                  icon: icon,
                  route: route,
                  color: Color(color),
                  isEnabled: isValid,
                  onDisabledTap: !isValid
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('المسار "$title" غير متاح حاليًا'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      : null,
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildAdminToolsSection(BuildContext context) {
    const tools = [
      ('إدارة المستخدمين', Icons.manage_accounts, '/users'),
      ('إدارة الخدمات', Icons.build, '/services'),
      ('التقارير المتقدمة', Icons.assessment, '/reports'),
      ('الإعدادات العامة', Icons.settings, '/settings'),
      ('إدارة المهندسين', Icons.engineering, '/engineers'),
      ('إدارة الفواتير', Icons.receipt_long, '/reports'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الأدوات الإدارية',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          itemBuilder: (context, index) {
            final (title, icon, route) = tools[index];
            return AdminToolItem(
              title: title,
              icon: icon,
              route: route,
            );
          },
        ),
      ],
    );
  }

  String _getMetricValue(Map<String, dynamic> metrics, String field) {
    switch (field) {
      case 'todayRevenue':
        final value = metrics['todayRevenue'] as num? ?? 0;
        return '${value.toStringAsFixed(0)} ريال';
      case 'monthRevenue':
        final value = metrics['monthRevenue'] as num? ?? 0;
        return '${value.toStringAsFixed(0)} ريال';
      case 'totalRevenue':
        final value = metrics['totalRevenue'] as num? ?? 0;
        return '${value.toStringAsFixed(0)} ريال';
      default:
        return '0';
    }
  }
}
