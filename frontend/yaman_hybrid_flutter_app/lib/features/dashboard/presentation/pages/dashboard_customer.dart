import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../data/dashboard_controller.dart';
import '../../data/role_navigation_logic.dart';
import '../widgets/animated_stat_card.dart';
import '../widgets/dashboard_skeleton_loader.dart';

class DashboardCustomerPage extends ConsumerStatefulWidget {
  const DashboardCustomerPage({super.key});

  @override
  ConsumerState<DashboardCustomerPage> createState() => _DashboardCustomerPageState();
}

class _DashboardCustomerPageState extends ConsumerState<DashboardCustomerPage> {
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
    final dashboardStats = ref.watch(dashboardStatsProvider('customer'));

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم العميل'),
          elevation: 2,
          actions: [
            FutureBuilder(
              future: _roleNavigation.getCurrentUserName(),
              builder: (context, snapshot) {
                final name = snapshot.data ?? 'العميل';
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
                                color: const Color(0xFF06B6D4).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'عميل',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF06B6D4),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF06B6D4).withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.person,
                            color: Color(0xFF06B6D4),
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
            ref.refresh(dashboardStatsProvider('customer')); // ignore: unused_result
            ref.refresh(workOrdersSummaryProvider); // ignore: unused_result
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
                  loading: () => const DashboardSkeletonLoader(itemCount: 4),
                  error: (err, stack) => Center(
                    child: Text('خطأ: ${err.toString()}'),
                  ),
                ),
                const SizedBox(height: 24),
                _buildOrderStatusSection(context, ref),
                const SizedBox(height: 24),
                _buildQuickActionsSection(context),
              ],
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
          color: Color(0xFF06B6D4),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF06B6D4).withValues(alpha: 0.2),
              child: const Icon(
                Icons.person,
                size: 36,
                color: Color(0xFF06B6D4),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'أهلاً بك، العميل',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تابع حالة طلباتك وخدماتك',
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
        'title': 'إجمالي الطلبات',
        'value': stats.totalOrders.toString(),
        'icon': Icons.shopping_bag,
        'color': const Color(0xFF3B82F6),
      },
      {
        'title': 'قيد التنفيذ',
        'value': stats.inProgress.toString(),
        'icon': Icons.pending_actions,
        'color': const Color(0xFFF59E0B),
      },
      {
        'title': 'طلبات مكتملة',
        'value': stats.completed.toString(),
        'icon': Icons.check_circle_outline,
        'color': const Color(0xFF10B981),
      },
      {
        'title': 'معلقة',
        'value': stats.pending.toString(),
        'icon': Icons.schedule,
        'color': const Color(0xFFEF4444),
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

  Widget _buildOrderStatusSection(BuildContext context, WidgetRef ref) {
    final workOrders = ref.watch(workOrdersSummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'حالة طلباتك',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        workOrders.when(
          data: (orders) => ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = orders[index];
              final status = order['status'] as String? ?? 'Unknown';
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _getStatusColor(status),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order['order_number'] ?? '#ORDER001',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order['vehicle_info'] ?? 'المركبة',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildProgressIndicator(status),
                    ],
                  ),
                ),
              );
            },
          ),
          loading: () => const DashboardSkeletonLoader(itemCount: 3),
          error: (err, stack) => Center(
            child: Text('خطأ: ${err.toString()}'),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(String status) {
    double progress = 0.0;
    String progressText = '';

    switch (status.toLowerCase()) {
      case 'pending':
        progress = 0.25;
        progressText = 'تحت المراجعة';
        break;
      case 'in progress':
      case 'in_progress':
        progress = 0.75;
        progressText = 'قيد التنفيذ';
        break;
      case 'completed':
        progress = 1.0;
        progressText = 'مكتمل';
        break;
      default:
        progress = 0.0;
        progressText = 'جديد';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              progressText,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getStatusColor(status),
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    return switch (status.toLowerCase()) {
      'pending' => const Color(0xFFF59E0B),
      'in progress' || 'in_progress' => const Color(0xFF3B82F6),
      'completed' => const Color(0xFF10B981),
      _ => const Color(0xFF6B7280),
    };
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    final actions = [
      {
        'title': 'المحادثات',
        'icon': Icons.chat,
        'color': const Color(0xFF8B5CF6),
        'route': '/chat',
      },
      {
        'title': 'الفواتير',
        'icon': Icons.receipt,
        'color': const Color(0xFF10B981),
        'route': '/reports',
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
        Row(
          children: actions.map((action) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: GestureDetector(
                  onTap: () => context.go(action['route'] as String),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: action['color'] as Color,
                        width: 1,
                      ),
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
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
