# Routing Architecture Guide

## Overview
This document explains the clean, centralized routing architecture for the application.

## Core Components

### 1. **AppRoutes** (`app_routes.dart`)
Centralized repository for all route definitions.

**Purpose:**
- Single source of truth for all route paths
- Type-safe route constants
- Prevents hardcoded route strings

**Usage:**
```dart
import '../../../../core/constants/app_routes.dart';

// Navigate to admin dashboard
context.go(AppRoutes.adminDashboard);

// Create parametrized routes
final route = AppRoutes.workOrderDetails(workOrderId);
context.go(route);
```

**Route Categories:**
- Authentication Routes (login, register, splash, etc.)
- Dashboard Routes (admin, supervisor, engineer, sales, customer)
- Feature Routes (work orders, inspections, reports, etc.)
- Utility Routes (settings, profile, notifications, etc.)

### 2. **RoleRouter** (`role_router.dart`)
Role-to-dashboard resolver.

**Purpose:**
- Resolve dashboard paths based on user role
- Handle multi-role scenarios
- Provide role validation utilities

**Usage:**
```dart
import '../../../../core/routing/role_router.dart';

// Get dashboard for a specific role
final dashboard = RoleRouter.resolveDashboardByRole('admin');
// Returns: AppRoutes.adminDashboard

// Check if role is valid
final isValid = RoleRouter.isValidRole('sales');

// Check for multi-role scenarios
if (RoleRouter.isMultiRoleString(roleString)) {
  context.go(AppRoutes.roleSelection);
}
```

**Supported Roles:**
- `admin` → `/admin-dashboard`
- `supervisor` → `/dashboard/supervisor`
- `engineer` → `/dashboard/engineer`
- `sales` → `/dashboard/sales`
- `customer`/`client` → `/dashboard/customer`

### 3. **Login Screen Refactoring**
The login screen uses centralized routing without hardcoded paths.

**Key Changes:**
```dart
// BEFORE (Anti-pattern)
context.go('/admin-dashboard');  // ❌ Hardcoded

// AFTER (Clean Architecture)
final dashboard = RoleRouter.resolveDashboardByRole(role);
context.go(dashboard);  // ✅ Centralized
```

**Navigation Logic:**
```dart
void _navigateByRole(AuthTokenData tokenData) {
  final role = tokenData.role;

  if (RoleRouter.isMultiRoleString(role)) {
    context.go(AppRoutes.roleSelection);
  } else {
    final dashboard = RoleRouter.resolveDashboardByRole(role);
    context.go(dashboard);
  }
}
```

## Dashboard Route Registration

All dashboards are explicitly registered in GoRouter:

```dart
// Admin Dashboard
GoRoute(
  path: AppRoutes.adminDashboard,  // '/admin-dashboard'
  name: 'admin-dashboard',
  builder: (context, state) => const AdminDashboardPage(),
),

// Supervisor Dashboard
GoRoute(
  path: AppRoutes.supervisorDashboard,  // '/dashboard/supervisor'
  name: 'dashboard-supervisor',
  builder: (context, state) => const DashboardSupervisorPage(),
),

// Engineer Dashboard
GoRoute(
  path: AppRoutes.engineerDashboard,  // '/dashboard/engineer'
  name: 'dashboard-engineer',
  builder: (context, state) => const DashboardEngineerPage(),
),

// Sales Dashboard
GoRoute(
  path: AppRoutes.salesDashboard,  // '/dashboard/sales'
  name: 'sales-dashboard',
  builder: (context, state) => const SalesDashboardPage(),
),

// Customer Dashboard
GoRoute(
  path: AppRoutes.customerDashboard,  // '/dashboard/customer'
  name: 'dashboard-customer',
  builder: (context, state) => const DashboardCustomerPage(),
),
```

## GoRouter Guards & Redirects

### Authentication Guard
```dart
redirect: (context, state) {
  final userSession = MockAuthRepository.currentSession;
  final role = userSession?.role;

  final isPublicRoute = state.uri.path == AppRoutes.splash ||
      state.uri.path == AppRoutes.login ||
      state.uri.path == AppRoutes.register ||
      state.uri.path == AppRoutes.otpVerification ||
      state.uri.path == AppRoutes.roleSelection;

  // Redirect unauthenticated users to login
  if (role == null && !isPublicRoute) {
    return AppRoutes.login;
  }

  // Block unauthorized access
  if (role != null && !AuthorizationHelper.canAccessPath(role, state.uri.path)) {
    return AppRoutes.unauthorized;
  }

  // Redirect authenticated users away from login/splash
  if (role != null && (state.uri.path == AppRoutes.splash || 
                       state.uri.path == AppRoutes.login)) {
    return AppRoutes.getRoleBasedDashboard(role);
  }

  return null;
}
```

### Error Handling
```dart
errorBuilder: (context, state) {
  final userSession = MockAuthRepository.currentSession;
  final role = userSession?.role;
  final redirectRoute = role != null 
      ? AppRoutes.getRoleBasedDashboard(role)
      : AppRoutes.login;

  return Scaffold(
    appBar: AppBar(title: const Text('خطأ في الملاحة')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.red),
          const SizedBox(height: 24),
          Text('الصفحة غير موجودة'),
          Text('المسار المطلوب: ${state.uri.path}'),
          if (state.error != null) Text(state.error.toString()),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => context.go(redirectRoute),
            icon: const Icon(Icons.home),
            label: Text(role != null ? 'العودة إلى لوحة التحكم' : 'الذهاب للدخول'),
          ),
        ],
      ),
    ),
  );
}
```

## Best Practices

### ✅ DO's
- Always use `AppRoutes` constants for navigation
- Use `RoleRouter` for role-based routing
- Implement proper guards in GoRouter redirect
- Define all routes explicitly in GoRouter
- Use role-aware redirects in error handlers

### ❌ DON'Ts
- Don't hardcode route strings in components
- Don't use `context.go('/dashboard')` directly
- Don't skip dashboard route definitions
- Don't duplicate route paths
- Don't assume authenticated state in navigation

## Migration Checklist

If updating existing code:

- [ ] Replace all hardcoded routes with `AppRoutes` constants
- [ ] Update navigation logic to use `RoleRouter`
- [ ] Remove duplicate route definitions
- [ ] Verify all dashboards are registered
- [ ] Test role-based redirects
- [ ] Verify error handling works correctly

## File Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_routes.dart          # Route definitions
│   ├── routing/
│   │   ├── role_router.dart          # Role resolver
│   │   └── ROUTING_GUIDE.md          # This file
│   └── services/
│       └── navigation_service.dart    # GoRouter configuration
└── features/
    └── auth/
        └── presentation/
            └── pages/
                └── login_page.dart    # Uses RoleRouter
```

## Testing

### Unit Tests for RoleRouter
```dart
test('resolveDashboardByRole returns correct dashboard for admin', () {
  final route = RoleRouter.resolveDashboardByRole('admin');
  expect(route, AppRoutes.adminDashboard);
});

test('isMultiRoleString correctly identifies multi-role strings', () {
  expect(RoleRouter.isMultiRoleString('admin,supervisor'), true);
  expect(RoleRouter.isMultiRoleString('admin'), false);
});
```

### Integration Tests
```dart
test('login navigation redirects to correct dashboard', (WidgetTester tester) async {
  // Test that successful login navigates to correct dashboard based on role
});

test('unauthorized access redirects to unauthorized page', (WidgetTester tester) async {
  // Test that accessing restricted routes redirects properly
});
```

## Troubleshooting

### Issue: "No routes for location '/unknown-path'"
**Solution:** Ensure the route is:
1. Defined in `AppRoutes`
2. Registered in GoRouter
3. Using the correct path syntax

### Issue: "Cannot navigate to dashboard after login"
**Solution:** Check that:
1. `_navigateByRole` is using `RoleRouter.resolveDashboardByRole()`
2. The role string matches one in `RoleRouter._roleDashboardMap`
3. The dashboard is registered in GoRouter

### Issue: "User can access unauthorized routes"
**Solution:** Verify:
1. GoRouter redirect logic is checking authorization
2. `AuthorizationHelper.canAccessPath()` is implemented correctly
3. Roles are being loaded correctly from auth state

## Version History

- **v1.0** (2025-12-15): Initial implementation with centralized routing, role resolver, and proper guards
