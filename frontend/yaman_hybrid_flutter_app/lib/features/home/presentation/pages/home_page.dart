import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaman_hybrid_flutter_app/generated/app_localizations.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/role_provider.dart';
import '../../domain/models/user_dashboard_model.dart';
import '../providers/home_providers.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/summary_card.dart';
import '../widgets/role_specific_section.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/recent_activities.dart';
import '../widgets/status_alerts.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _currentLocale = 'ar';

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);
    final summaryCards = ref.watch(roleBasedSummaryCardsProvider);
    final stats = ref.watch(dashboardStatisticsProvider);
    final activities = ref.watch(recentActivitiesProvider);
    final alerts = ref.watch(systemAlertsProvider);

    return Directionality(
      textDirection: _currentLocale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: HomeAppBar(
          onLanguageToggle: _toggleLanguage,
          currentLocale: _currentLocale,
        ),
        drawer: _buildDrawer(context, role),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildWelcomeSection(context, role),
                  const SizedBox(height: 24),
                  _buildSummaryCardsGrid(
                    context,
                    constraints,
                    summaryCards,
                  ),
                  const SizedBox(height: 24),
                  if (role == UserRole.admin)
                    DashboardCharts(statistics: stats),
                  if (role == UserRole.admin)
                    const SizedBox(height: 24),
                  if (role != null)
                    RoleSpecificSection(role: role),
                  const SizedBox(height: 24),
                  StatusAlerts(alerts: alerts),
                  const SizedBox(height: 24),
                  RecentActivities(activities: activities),
                  const SizedBox(height: 24),
                  _buildQuickActionsSection(context, role),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context, UserRole? role) {
    final l10n = AppLocalizations.of(context)!;
    final greeting = _getGreeting(l10n);
    final roleText = _getRoleText(role, l10n);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF00A651),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.welcomeMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(roleText),
              backgroundColor: const Color(0xFF00A651).withValues(alpha: 0.1),
              labelStyle: const TextStyle(color: Color(0xFF00A651)),
              avatar: const Icon(
                Icons.verified_user,
                color: Color(0xFF00A651),
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCardsGrid(
    BuildContext context,
    BoxConstraints constraints,
    List<SummaryCard> cards,
  ) {
    final l10n = AppLocalizations.of(context)!;
    int columns;
    if (constraints.maxWidth >= 1000) {
      columns = 4;
    } else if (constraints.maxWidth >= 600) {
      columns = 2;
    } else {
      columns = 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dashboard,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            return SummaryCardWidget(
              card: cards[index],
              onTap: () {
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, UserRole? role) {
    final l10n = AppLocalizations.of(context)!;
    final actions = _getQuickActionsForRole(role, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إجراءات سريعة',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _buildActionButton(context, action);
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    ({String label, IconData icon, VoidCallback onTap}) action,
  ) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              action.icon,
              size: 40,
              color: const Color(0xFF00A651),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, UserRole? role) {
    final l10n = AppLocalizations.of(context)!;
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF00A651),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white24,
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'محمد علي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _getRoleText(role, l10n),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            icon: Icons.home,
            label: 'الرئيسية',
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            icon: Icons.fact_check,
            label: 'فحوصات المركبات',
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            icon: Icons.assignment,
            label: l10n.workOrders,
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            icon: Icons.chat,
            label: l10n.chat,
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            icon: Icons.analytics,
            label: l10n.reports,
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            icon: Icons.settings,
            label: l10n.settings,
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          _buildDrawerItem(
            icon: Icons.logout,
            label: l10n.logout,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF00A651)),
      title: Text(label),
      onTap: onTap,
    );
  }

  List<({String label, IconData icon, VoidCallback onTap})> _getQuickActionsForRole(
    UserRole? role,
    AppLocalizations l10n,
  ) {
    switch (role) {
      case UserRole.admin:
        return [
          (label: 'التقارير', icon: Icons.analytics, onTap: () {}),
          (label: 'إدارة الفريق', icon: Icons.people, onTap: () {}),
          (label: l10n.settings, icon: Icons.settings, onTap: () {}),
          (label: l10n.customers, icon: Icons.person, onTap: () {}),
        ];
      case UserRole.supervisor:
        return [
          (label: 'الفحوصات النهائية', icon: Icons.fact_check, onTap: () {}),
          (label: 'المهام المتأخرة', icon: Icons.schedule, onTap: () {}),
          (label: 'تقييم الأداء', icon: Icons.assessment, onTap: () {}),
          (label: l10n.reports, icon: Icons.analytics, onTap: () {}),
        ];
      case UserRole.engineer:
        return [
          (label: 'مهامي', icon: Icons.assignment, onTap: () {}),
          (label: 'رفع الصور', icon: Icons.camera_alt, onTap: () {}),
          (label: 'التقدم', icon: Icons.trending_up, onTap: () {}),
          (label: l10n.aiAssistant, icon: Icons.help, onTap: () {}),
        ];
      case UserRole.sales:
        return [
          (label: 'التسليمات', icon: Icons.local_shipping, onTap: () {}),
          (label: l10n.customers, icon: Icons.person, onTap: () {}),
          (label: 'العروض', icon: Icons.note, onTap: () {}),
          (label: l10n.revenue, icon: Icons.attach_money, onTap: () {}),
        ];
      case UserRole.client:
        return [
          (label: 'حالة السيارة', icon: Icons.directions_car, onTap: () {}),
          (label: l10n.chat, icon: Icons.chat, onTap: () {}),
          (label: l10n.reports, icon: Icons.receipt, onTap: () {}),
          (label: 'السجل', icon: Icons.history, onTap: () {}),
        ];
      default:
        return [];
    }
  }

  String _getGreeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return '${l10n.welcome} 🌅';
    } else if (hour < 17) {
      return '${l10n.welcome} 🌤️';
    } else {
      return '${l10n.welcome} 🌙';
    }
  }

  String _getRoleText(UserRole? role, AppLocalizations l10n) {
    switch (role) {
      case UserRole.admin:
        return l10n.admin;
      case UserRole.supervisor:
        return l10n.supervisor;
      case UserRole.engineer:
        return l10n.engineer;
      case UserRole.sales:
        return l10n.sales;
      case UserRole.client:
        return l10n.client;
      default:
        return l10n.name;
    }
  }

  void _toggleLanguage() {
    setState(() {
      _currentLocale = _currentLocale == 'ar' ? 'en' : 'ar';
    });
  }
}
