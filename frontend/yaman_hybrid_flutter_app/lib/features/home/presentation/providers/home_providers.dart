import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../domain/models/user_dashboard_model.dart';

final currentUserProvider = StateProvider<UserModel?>((ref) {
  return UserModel(
    id: '1',
    name: 'محمد علي',
    email: 'mohammad.ali@example.com',
    avatarUrl: null,
    role: UserRole.admin,
    createdAt: DateTime.now(),
  );
});

final dashboardStatisticsProvider = Provider<DashboardStatistics>((ref) {
  return DashboardStatistics(
    activeTasks: 12,
    vehiclesUnderMaintenance: 8,
    lateTasks: 3,
    todayRevenue: 5250.00,
    completedInspections: 45,
    pendingApprovals: 7,
    readyForDelivery: 5,
    totalEngineers: 15,
  );
});

final roleBasedSummaryCardsProvider =
    StateNotifierProvider<SummaryCardsNotifier, List<SummaryCard>>((ref) {
  return SummaryCardsNotifier(ref);
});

class SummaryCardsNotifier extends StateNotifier<List<SummaryCard>> {
  final Ref ref;

  SummaryCardsNotifier(this.ref)
      : super([]) {
    _buildCards();
  }

  void _buildCards() {
    final role = ref.watch(roleBasedUserRoleProvider);
    final stats = ref.watch(dashboardStatisticsProvider);

    final cards = _getCardsForRole(role, stats);
    state = cards;
  }

  List<SummaryCard> _getCardsForRole(UserRole? role, DashboardStatistics stats) {
    switch (role) {
      case UserRole.admin:
        return [
          SummaryCard(
            title: 'المهام النشطة',
            value: stats.activeTasks,
            subtitle: 'مهام جارية',
            icon: IconType.tasks,
            type: CardType.primary,
          ),
          SummaryCard(
            title: 'السيارات تحت الصيانة',
            value: stats.vehiclesUnderMaintenance,
            subtitle: 'تحت الصيانة',
            icon: IconType.vehicles,
            type: CardType.info,
          ),
          SummaryCard(
            title: 'المهام المتأخرة',
            value: stats.lateTasks,
            subtitle: 'متأخرة عن الموعد',
            icon: IconType.late,
            type: CardType.warning,
          ),
          SummaryCard(
            title: 'إيرادات اليوم',
            value: '${stats.todayRevenue} ريال',
            subtitle: 'إجمالي اليوم',
            icon: IconType.revenue,
            type: CardType.success,
          ),
          SummaryCard(
            title: 'إجمالي المهندسين',
            value: stats.totalEngineers,
            subtitle: 'مهندسين نشطين',
            icon: IconType.engineers,
            type: CardType.primary,
          ),
        ];

      case UserRole.supervisor:
        return [
          SummaryCard(
            title: 'الفحوصات المكتملة',
            value: stats.completedInspections,
            subtitle: 'فحوصات اليوم',
            icon: IconType.inspections,
            type: CardType.success,
          ),
          SummaryCard(
            title: 'بانتظار الفحص النهائي',
            value: stats.vehiclesUnderMaintenance,
            subtitle: 'جاهزة للفحص',
            icon: IconType.vehicles,
            type: CardType.warning,
          ),
          SummaryCard(
            title: 'المهام المتأخرة',
            value: stats.lateTasks,
            subtitle: 'متأخرة عن الموعد',
            icon: IconType.late,
            type: CardType.warning,
          ),
          SummaryCard(
            title: 'المهام النشطة',
            value: stats.activeTasks,
            subtitle: 'مهام جارية',
            icon: IconType.tasks,
            type: CardType.primary,
          ),
        ];

      case UserRole.engineer:
        return [
          SummaryCard(
            title: 'مهامي اليوم',
            value: 6,
            subtitle: 'مهام مكلف بها',
            icon: IconType.tasks,
            type: CardType.primary,
          ),
          SummaryCard(
            title: 'المهام المكتملة',
            value: 4,
            subtitle: 'أكملتها اليوم',
            icon: IconType.chart,
            type: CardType.success,
          ),
          SummaryCard(
            title: 'المتبقي',
            value: 2,
            subtitle: 'مهام متبقية',
            icon: IconType.late,
            type: CardType.warning,
          ),
        ];

      case UserRole.sales:
        return [
          SummaryCard(
            title: 'جاهزة للتسليم',
            value: stats.readyForDelivery,
            subtitle: 'سيارات',
            icon: IconType.delivery,
            type: CardType.success,
          ),
          SummaryCard(
            title: 'بانتظار الموافقة',
            value: stats.pendingApprovals,
            subtitle: 'عروض أسعار',
            icon: IconType.approvals,
            type: CardType.warning,
          ),
          SummaryCard(
            title: 'إيرادات اليوم',
            value: '${stats.todayRevenue} ريال',
            subtitle: 'إجمالي اليوم',
            icon: IconType.revenue,
            type: CardType.success,
          ),
        ];

      case UserRole.client:
        return [
          SummaryCard(
            title: 'حالة سيارتي',
            value: 'تحت الصيانة',
            subtitle: 'تقدم: 65%',
            icon: IconType.vehicles,
            type: CardType.info,
          ),
          SummaryCard(
            title: 'تاريخ التسليم المتوقع',
            value: 'غدًا',
            subtitle: '2025-12-06',
            icon: IconType.chart,
            type: CardType.success,
          ),
          SummaryCard(
            title: 'التكلفة المتوقعة',
            value: '2,500 ريال',
            subtitle: 'حسب العرض',
            icon: IconType.revenue,
            type: CardType.primary,
          ),
        ];

      default:
        return [];
    }
  }
}

final roleBasedUserRoleProvider = Provider<UserRole?>((ref) {
  return UserRole.admin;
});

final recentActivitiesProvider = Provider<List<Activity>>((ref) {
  final now = DateTime.now();

  final allActivities = [
    Activity(
      id: '1',
      title: 'فحص مكتمل',
      description: 'تم إكمال فحص السيارة بنجاح',
      type: ActivityType.inspection,
      timestamp: now.subtract(const Duration(minutes: 30)),
      userName: 'أحمد محمد',
      vehicleInfo: 'Toyota Camry - ABC123',
    ),
    Activity(
      id: '2',
      title: 'تسليم سيارة',
      description: 'تم تسليم السيارة للعميل',
      type: ActivityType.delivery,
      timestamp: now.subtract(const Duration(hours: 1)),
      userName: 'سارة علي',
      vehicleInfo: 'Honda Civic - XYZ789',
    ),
    Activity(
      id: '3',
      title: 'مهمة جديدة',
      description: 'تم تعيين مهمة صيانة جديدة',
      type: ActivityType.taskAssignment,
      timestamp: now.subtract(const Duration(hours: 2)),
      userName: 'نظام',
      vehicleInfo: 'BMW X5 - DEF456',
    ),
    Activity(
      id: '4',
      title: 'موافقة على الفحص',
      description: 'تمت الموافقة على نتائج الفحص',
      type: ActivityType.approval,
      timestamp: now.subtract(const Duration(hours: 3)),
      userName: 'محمود حسن',
      vehicleInfo: 'Hyundai Elantra - GHI012',
    ),
    Activity(
      id: '5',
      title: 'خدمة صيانة',
      description: 'اكتملت خدمة الصيانة الدورية',
      type: ActivityType.vehicleService,
      timestamp: now.subtract(const Duration(hours: 4)),
      userName: 'خالد سالم',
      vehicleInfo: 'Mercedes C-Class - JKL345',
    ),
  ];

  return allActivities.take(5).toList();
});

final systemAlertsProvider = Provider<List<SystemAlert>>((ref) {
  final role = ref.watch(roleBasedUserRoleProvider);
  final now = DateTime.now();

  final allAlerts = [
    SystemAlert(
      id: '1',
      title: 'مهام متأخرة',
      message: 'هناك 3 مهام تجاوزت موعدها النهائي',
      level: AlertLevel.warning,
      createdAt: now.subtract(const Duration(hours: 1)),
      actionLabel: 'عرض المهام',
    ),
    SystemAlert(
      id: '2',
      title: 'صيانة دورية',
      message: 'السيارة Honda Civic تحتاج صيانة دورية',
      level: AlertLevel.info,
      createdAt: now.subtract(const Duration(hours: 2)),
      actionLabel: 'جدولة الصيانة',
    ),
  ];

  if (role == UserRole.admin) {
    allAlerts.add(
      SystemAlert(
        id: '3',
        title: 'مهندسين غير نشطين',
        message: 'عدد المهندسين النشطين انخفض إلى 12',
        level: AlertLevel.warning,
        createdAt: now.subtract(const Duration(hours: 3)),
        actionLabel: 'عرض التفاصيل',
      ),
    );
  }

  if (role == UserRole.sales) {
    allAlerts.add(
      SystemAlert(
        id: '4',
        title: 'عرض أسعار قيد الانتظار',
        message: 'لديك 5 عروض أسعار بانتظار الموافقة',
        level: AlertLevel.info,
        createdAt: now.subtract(const Duration(hours: 2)),
        actionLabel: 'عرض العروض',
      ),
    );
  }

  if (role == UserRole.client) {
    allAlerts.add(
      SystemAlert(
        id: '5',
        title: 'سيارتك جاهزة',
        message: 'تم إكمال صيانة سيارتك وهي جاهزة للاستلام',
        level: AlertLevel.success,
        createdAt: now.subtract(const Duration(minutes: 15)),
        actionLabel: 'تأكيد الاستلام',
      ),
    );
  }

  return allAlerts;
});
