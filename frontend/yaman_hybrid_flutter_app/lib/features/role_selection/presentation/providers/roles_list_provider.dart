import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/user_role.dart';
import '../pages/role_selection_page.dart';

final rolesListProvider = Provider<List<RoleData>>((ref) {
  return [
    RoleData(
      role: UserRole.admin,
      arabicName: 'المسؤول',
      englishName: 'Administrator',
      arabicDescription: 'إدارة جميع عمليات النظام والمستخدمين',
      englishDescription: 'Manage all system operations and users',
      icon: Icons.admin_panel_settings,
      color: const Color(0xFF00A651),
    ),
    RoleData(
      role: UserRole.supervisor,
      arabicName: 'المشرف',
      englishName: 'Supervisor',
      arabicDescription: 'الإشراف على المهام والفريق وضمان الجودة',
      englishDescription: 'Supervise tasks, team, and quality assurance',
      icon: Icons.supervisor_account,
      color: const Color(0xFF00A651),
    ),
    RoleData(
      role: UserRole.engineer,
      arabicName: 'المهندس',
      englishName: 'Engineer',
      arabicDescription: 'تنفيذ المهام والفحوصات الفنية',
      englishDescription: 'Execute tasks and technical inspections',
      icon: Icons.build,
      color: const Color(0xFF00A651),
    ),
    RoleData(
      role: UserRole.sales,
      arabicName: 'المبيعات',
      englishName: 'Sales',
      arabicDescription: 'إدارة العروض والطلبات والعملاء',
      englishDescription: 'Manage quotes, orders, and customers',
      icon: Icons.point_of_sale,
      color: const Color(0xFF00A651),
    ),
    RoleData(
      role: UserRole.client,
      arabicName: 'العميل',
      englishName: 'Customer',
      arabicDescription: 'عرض حالة الطلبات والخدمات',
      englishDescription: 'View order status and services',
      icon: Icons.person,
      color: const Color(0xFF00A651),
    ),
  ];
});
