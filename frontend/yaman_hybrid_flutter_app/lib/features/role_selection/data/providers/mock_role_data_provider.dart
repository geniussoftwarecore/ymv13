import 'package:flutter/material.dart';
import '../models/role_model.dart';

class MockRoleDataProvider {
  static final List<RoleModel> mockRoles = [
    const RoleModel(
      id: '1',
      roleCode: 'client',
      roleName: 'Client',
      roleNameAr: 'العميل',
      description: 'Receive services, track progress, and provide feedback',
      descriptionAr: 'استقبال الخدمات والمتابعة وتقديم الملاحظات',
      icon: Icons.person_outline,
      primaryColor: Color(0xFF2196F3),
      secondaryColor: Color(0xFFBBDEFB),
      dashboardRoute: '/dashboard/customer',
      permissions: [
        'view_work_orders',
        'view_quotes',
        'submit_feedback',
        'track_vehicle',
      ],
    ),
    const RoleModel(
      id: '2',
      roleCode: 'sales',
      roleName: 'Sales',
      roleNameAr: 'المبيعات',
      description: 'Manage quotes, contracts, and sales with customers',
      descriptionAr: 'إدارة العروض والتعاقدات والمبيعات مع العملاء',
      icon: Icons.shopping_cart_outlined,
      primaryColor: Color(0xFFFF9800),
      secondaryColor: Color(0xFFFFE0B2),
      dashboardRoute: '/dashboard/sales',
      permissions: [
        'create_quote',
        'view_customers',
        'manage_orders',
        'view_analytics',
        'export_reports',
      ],
    ),
    const RoleModel(
      id: '3',
      roleCode: 'engineer',
      roleName: 'Engineer',
      roleNameAr: 'المهندس',
      description: 'Execute services, technical tasks, and submit reports',
      descriptionAr: 'تنفيذ الخدمات والمهام الفنية وتقديم التقارير',
      icon: Icons.engineering,
      primaryColor: Color(0xFF4CAF50),
      secondaryColor: Color(0xFFC8E6C9),
      dashboardRoute: '/dashboard/engineer',
      permissions: [
        'view_work_orders',
        'update_progress',
        'add_inspection',
        'upload_photos',
        'submit_report',
        'manage_inventory',
      ],
    ),
    const RoleModel(
      id: '4',
      roleCode: 'supervisor',
      roleName: 'Supervisor',
      roleNameAr: 'المشرف',
      description: 'Oversee team and verify work quality',
      descriptionAr: 'الإشراف على الفريق والتحقق من جودة العمل',
      icon: Icons.group_outlined,
      primaryColor: Color(0xFFF44336),
      secondaryColor: Color(0xFFFFCDD2),
      dashboardRoute: '/dashboard/supervisor',
      permissions: [
        'view_all_work_orders',
        'approve_work',
        'quality_check',
        'manage_team',
        'view_reports',
        'assign_tasks',
      ],
    ),
    const RoleModel(
      id: '5',
      roleCode: 'admin',
      roleName: 'Administrator',
      roleNameAr: 'مسؤول النظام',
      description: 'Manage users, system, permissions, and comprehensive reports',
      descriptionAr: 'إدارة المستخدمين والنظام والصلاحيات والتقارير الشاملة',
      icon: Icons.admin_panel_settings_outlined,
      primaryColor: Color(0xFF2E7D32),
      secondaryColor: Color(0xFFA5D6A7),
      dashboardRoute: '/admin-dashboard',
      permissions: [
        'manage_users',
        'system_settings',
        'view_all_data',
        'generate_reports',
        'audit_logs',
        'backup_system',
        'manage_roles',
        'view_analytics',
      ],
    ),
  ];

  static List<RoleModel> getAllRoles() => List.unmodifiable(mockRoles);

  static RoleModel? getRoleByCode(String roleCode) {
    try {
      return mockRoles.firstWhere(
        (role) => role.roleCode == roleCode,
      );
    } catch (_) {
      return null;
    }
  }

  static List<RoleModel> searchRoles(String query) {
    final lowerQuery = query.toLowerCase();
    return mockRoles
        .where(
          (role) =>
              role.roleName.toLowerCase().contains(lowerQuery) ||
              role.roleNameAr.contains(query),
        )
        .toList();
  }
}
