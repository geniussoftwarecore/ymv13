import '../../../auth/domain/models/user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final UserRole role;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.role,
    required this.createdAt,
  });
}

class DashboardStatistics {
  final int activeTasks;
  final int vehiclesUnderMaintenance;
  final int lateTasks;
  final double todayRevenue;
  final int completedInspections;
  final int pendingApprovals;
  final int readyForDelivery;
  final int totalEngineers;

  DashboardStatistics({
    required this.activeTasks,
    required this.vehiclesUnderMaintenance,
    required this.lateTasks,
    required this.todayRevenue,
    required this.completedInspections,
    required this.pendingApprovals,
    required this.readyForDelivery,
    required this.totalEngineers,
  });
}

class SummaryCard {
  final String title;
  final dynamic value;
  final String? subtitle;
  final IconType icon;
  final CardType type;

  SummaryCard({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.type,
  });
}

enum IconType {
  tasks,
  vehicles,
  late,
  revenue,
  inspections,
  approvals,
  delivery,
  engineers,
  chart,
  customer,
}

enum CardType {
  primary,
  warning,
  success,
  info,
}

enum ActivityType {
  inspection,
  delivery,
  maintenance,
  approval,
  taskAssignment,
  taskCompletion,
  vehicleService,
  customerPickup,
}

class Activity {
  final String id;
  final String title;
  final String description;
  final ActivityType type;
  final DateTime timestamp;
  final String? userName;
  final String? vehicleInfo;
  final bool isRead;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.timestamp,
    this.userName,
    this.vehicleInfo,
    this.isRead = false,
  });
}

enum AlertLevel {
  info,
  warning,
  error,
  success,
}

class SystemAlert {
  final String id;
  final String title;
  final String message;
  final AlertLevel level;
  final DateTime createdAt;
  final bool isDismissed;
  final String? actionLabel;

  SystemAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.level,
    required this.createdAt,
    this.isDismissed = false,
    this.actionLabel,
  });
}
