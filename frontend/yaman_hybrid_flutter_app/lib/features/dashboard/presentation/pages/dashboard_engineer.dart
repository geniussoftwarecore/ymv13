import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../data/dashboard_controller.dart';
import '../../data/role_navigation_logic.dart';
import '../widgets/dashboard_skeleton_loader.dart';

class DashboardEngineerPage extends ConsumerStatefulWidget {
  const DashboardEngineerPage({super.key});

  @override
  ConsumerState<DashboardEngineerPage> createState() => _DashboardEngineerPageState();
}

class _DashboardEngineerPageState extends ConsumerState<DashboardEngineerPage> {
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

  void _startNewInspection() {
    context.push('/inspections/start');
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final dashboardStats = ref.watch(dashboardStatsProvider('engineer'));

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم المهندس'),
          elevation: 2,
          actions: [
            FutureBuilder(
              future: _roleNavigation.getCurrentUserName(),
              builder: (context, snapshot) {
                final name = snapshot.data ?? 'المهندس';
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
                                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'مهندس',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.engineering,
                            color: Color(0xFF10B981),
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
            ref.refresh(dashboardStatsProvider('engineer')); // ignore: unused_result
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
                _buildStartInspectionButton(),
                const SizedBox(height: 24),
                dashboardStats.when(
                  data: (stats) => _buildDashboardCards(context, stats),
                  loading: () => const DashboardSkeletonLoader(itemCount: 5),
                  error: (err, stack) => Center(
                    child: Text('خطأ: ${err.toString()}'),
                  ),
                ),
                const SizedBox(height: 24),
                _buildNotificationsSection(context),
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
          color: Color(0xFF10B981),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
              child: const Icon(
                Icons.engineering,
                size: 36,
                color: Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'أهلاً بك، المهندس',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'مرحباً بك في منطقة عملك',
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

  Widget _buildStartInspectionButton() {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: ElevatedButton(
        onPressed: _startNewInspection,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_circle_outline,
              size: 28,
              color: Colors.white,
            ),
            const SizedBox(height: 4),
            Text(
              'فحص جديد',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCards(BuildContext context, dynamic stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardCard(
          'فحوصاتي',
          stats.pending.toString(),
          Icons.document_scanner,
          const Color(0xFF3B82F6),
          () => context.go('/inspections'),
        ),
        const SizedBox(height: 16),
        _buildDashboardCard(
          'مهامي الحالية',
          stats.inProgress.toString(),
          Icons.assignment_turned_in,
          const Color(0xFFF59E0B),
          () => context.go('/tasks'),
        ),
        const SizedBox(height: 16),
        _buildDashboardCard(
          'المركبات تحت مسؤوليتي',
          stats.totalItems.toString(),
          Icons.directions_car,
          const Color(0xFF06B6D4),
          () => context.go('/vehicles'),
        ),
        const SizedBox(height: 16),
        _buildDashboardCard(
          'ساعات العمل',
          '${stats.completed}/8',
          Icons.access_time,
          const Color(0xFF8B5CF6),
          () => context.go('/profile'),
        ),
        const SizedBox(height: 16),
        _buildDashboardCard(
          'الخدمات المفتوحة',
          (stats.totalItems - stats.completed).toString(),
          Icons.miscellaneous_services,
          const Color(0xFFEC4899),
          () => context.go('/services'),
        ),
      ],
    );
  }

  Widget _buildDashboardCard(
    String title,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsSection(BuildContext context) {
    final notifications = [
      {
        'type': 'service_assigned',
        'title': 'خدمة جديدة معينة لك',
        'message': 'تم تعيين صيانة محرك لسيارة تويوتا كاميري',
        'icon': Icons.handshake,
        'color': const Color(0xFF10B981),
      },
      {
        'type': 'car_arrival',
        'title': 'وصول مركبة جديدة',
        'message': 'وصلت مركبة جديدة لإجراء الفحص الأولي',
        'icon': Icons.directions_car,
        'color': const Color(0xFF3B82F6),
      },
      {
        'type': 'service_rerouted',
        'title': 'إعادة توجيه الخدمة',
        'message': 'تمت إعادة توجيه خدمة الكهرباء إليك',
        'icon': Icons.loop,
        'color': const Color(0xFFF59E0B),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الإشعارات',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: notifications.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final notification = notifications[index];
            return Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (notification['color'] as Color).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        notification['icon'] as IconData,
                        color: notification['color'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification['title'] as String,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notification['message'] as String,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.more_vert,
                      color: Colors.grey[400],
                      size: 20,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
