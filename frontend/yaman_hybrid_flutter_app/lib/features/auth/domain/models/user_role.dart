enum UserRole {
  client,
  sales,
  engineer,
  supervisor,
  admin,
}

extension UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.client:
        return 'client';
      case UserRole.sales:
        return 'sales';
      case UserRole.engineer:
        return 'engineer';
      case UserRole.supervisor:
        return 'supervisor';
      case UserRole.admin:
        return 'admin';
    }
  }

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'client':
        return UserRole.client;
      case 'sales':
        return UserRole.sales;
      case 'engineer':
        return UserRole.engineer;
      case 'supervisor':
        return UserRole.supervisor;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.client;
    }
  }
}
