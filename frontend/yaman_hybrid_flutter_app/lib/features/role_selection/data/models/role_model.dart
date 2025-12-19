import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

class RoleModel extends Equatable {
  final String id;
  final String roleCode;
  final String roleName;
  final String roleNameAr;
  final String description;
  final String descriptionAr;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final String dashboardRoute;
  final List<String> permissions;

  const RoleModel({
    required this.id,
    required this.roleCode,
    required this.roleName,
    required this.roleNameAr,
    required this.description,
    required this.descriptionAr,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.dashboardRoute,
    required this.permissions,
  });

  @override
  List<Object?> get props => [
        id,
        roleCode,
        roleName,
        roleNameAr,
        description,
        descriptionAr,
        icon,
        primaryColor,
        secondaryColor,
        dashboardRoute,
        permissions,
      ];

  String getLocalizedName(bool isArabic) {
    return isArabic ? roleNameAr : roleName;
  }

  String getLocalizedDescription(bool isArabic) {
    return isArabic ? descriptionAr : description;
  }

  bool hasPermission(String permission) {
    return permissions.contains(permission);
  }
}
