import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../data/dashboard_controller.dart';
import '../../data/role_navigation_logic.dart';
import '../widgets/animated_stat_card.dart';
import '../widgets/dashboard_skeleton_loader.dart';

class DashboardAdminPage extends ConsumerStatefulWidget {
  const DashboardAdminPage({super.key});

  @override
  ConsumerState<DashboardAdminPage> createState() => _DashboardAdminPageState();
}

class _DashboardAdminPageState extends ConsumerState<DashboardAdminPage> {
  late RoleNavigationLogic _roleNavigation;

  @override
  void initState() {
    super.initState();
    _roleNavigation = RoleNavigationLogic();
  }

  Future<void> _handleLogout() async {
    await _roleNavigation.clearUserSession();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final dashboardStats = ref.watch(dashboardStatsProvider('admin'));

    return Directionality(
      textDirection: locale.textDirection,
      child: PopScope(
        canPop: false,
        child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم الإدارة'),
          elevation: 2,
          actions: [
            FutureBuilder(
              future: _roleNavigation.getCurrentUserName(),
              builder: (context, snapshot) {
                final name = snapshot.data ?? 'مدير النظام';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: Row(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'مدير النظام',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF8B5CF6),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.admin_panel_settings,
                            color: Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'settings':
                    context.go('/settings');
                    break;
                  case 'logout':
                    _handleLogout();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      const Icon(Icons.settings_outlined),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.settings),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout_outlined),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.logout),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.refresh(dashboardStatsProvider('admin')); // ignore: unused_result
            ref.refresh(revenueStatsProvider); // ignore: unused_result
            return Future.delayed(const Duration(milliseconds: 500));
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 24),
                dashboardStats.when(
                  data: (stats) => _buildStatsGrid(context, stats),
                  loading: () => const DashboardSkeletonLoader(itemCount: 6),
                  error: (err, stack) => Center(
                    child: Text('خطأ: ${err.toString()}'),
                  ),
                ),
                const SizedBox(height: 24),
                _buildQuickActionsSection(context),
                const SizedBox(height: 24),
                _buildRevenueSection(context, ref),
              ],
            ),
          ),
        ),
      ),
        ),
    );
  }

  Widget _buildWelcomeSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Color(0xFF8B5CF6),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
              child: const Icon(
                Icons.admin_panel_settings,
                size: 36,
                color: Color(0xFF8B5CF6),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'أهلاً بك، مدير النظام',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'مرحباً بك في لوحة التحكم الرئيسية',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, dynamic stats) {
    final items = [
      {
        'title': 'إجمالي أوامر العمل',
        'value': stats.totalOrders.toString(),
        'icon': Icons.work_outline,
        'color': const Color(0xFF3B82F6),
      },
      {
        'title': 'أوامر قيد التنفيذ',
        'value': stats.inProgress.toString(),
        'icon': Icons.pending_actions,
        'color': const Color(0xFFF59E0B),
      },
      {
        'title': 'أوامر مكتملة',
        'value': stats.completed.toString(),
        'icon': Icons.check_circle_outline,
        'color': const Color(0xFF10B981),
      },
      {
        'title': 'أوامر معلقة',
        'value': stats.pending.toString(),
        'icon': Icons.schedule,
        'color': const Color(0xFFEF4444),
      },
      {
        'title': 'المستخدمون النشطون',
        'value': stats.activeUsers.toString(),
        'icon': Icons.people_outline,
        'color': const Color(0xFF8B5CF6),
      },
      {
        'title': 'الإيرادات',
        'value': '\$${stats.revenue.toStringAsFixed(2)}',
        'icon': Icons.attach_money,
        'color': const Color(0xFF06B6D4),
      },
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: items.map((item) {
        return AnimatedStatCard(
          title: item['title'] as String,
          value: item['value'] as String,
          icon: item['icon'] as IconData,
          color: item['color'] as Color,
        );
      }).toList(),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    final actions = [
      {
        'title': 'المستخدمون',
        'icon': Icons.people,
        'color': const Color(0xFF3B82F6),
        'route': '/users',
      },
      {
        'title': 'الخدمات',
        'icon': Icons.build,
        'color': const Color(0xFF10B981),
        'route': '/services',
      },
      {
        'title': 'المهندسون',
        'icon': Icons.engineering,
        'color': const Color(0xFF8B5CF6),
        'route': '/engineers',
      },
      {
        'title': 'أوامر العمل',
        'icon': Icons.work,
        'color': const Color(0xFFF59E0B),
        'route': '/work-orders',
      },
      {
        'title': 'التقارير',
        'icon': Icons.bar_chart,
        'color': const Color(0xFFEF4444),
        'route': '/reports',
      },
      {
        'title': 'التحليلات',
        'icon': Icons.analytics,
        'color': const Color(0xFF06B6D4),
        'route': '/analytics',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الإجراءات السريعة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: actions.map((action) {
            return GestureDetector(
              onTap: () => context.go(action['route'] as String),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      action['icon'] as IconData,
                      size: 32,
                      color: action['color'] as Color,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      action['title'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRevenueSection(BuildContext context, WidgetRef ref) {
    final revenueStats = ref.watch(revenueStatsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إحصائيات الإيرادات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        revenueStats.when(
          data: (data) => Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(
                color: Color(0xFF06B6D4),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'إجمالي الإيرادات',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${data['total']?.toString() ?? '0'}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF06B6D4),
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.trending_up,
                        size: 48,
                        color: Color(0xFF06B6D4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildRevenueMetric(
                        'هذا الشهر',
                        '\$${data['monthly']?.toString() ?? '0'}',
                      ),
                      _buildRevenueMetric(
                        'هذا العام',
                        '\$${data['yearly']?.toString() ?? '0'}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          loading: () => const SizedBox(
            height: 150,
            child: DashboardSkeletonLoader(itemCount: 1),
          ),
          error: (err, stack) => Center(
            child: Text('خطأ: ${err.toString()}'),
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueMetric(String label, String value) {
    return Expanded(
      child: Card(
        color: Colors.grey[100],
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
