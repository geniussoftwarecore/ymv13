import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/domain/models/user_role.dart';

class RoleSelectionException implements Exception {
  final String message;
  RoleSelectionException(this.message);

  @override
  String toString() => message;
}

class UnauthorizedRoleException extends RoleSelectionException {
  UnauthorizedRoleException() : super('لا تملك صلاحية الدخول بهذا الدور.');
}

class RoleSelectionState {
  final bool isLoading;
  final String? error;
  final AuthTokenData? tokenData;
  final List<UserRole> allowedRoles;
  final UserRole? selectedRole;

  const RoleSelectionState({
    this.isLoading = false,
    this.error,
    this.tokenData,
    this.allowedRoles = const [],
    this.selectedRole,
  });

  RoleSelectionState copyWith({
    bool? isLoading,
    String? error,
    AuthTokenData? tokenData,
    List<UserRole>? allowedRoles,
    UserRole? selectedRole,
  }) {
    return RoleSelectionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      tokenData: tokenData ?? this.tokenData,
      allowedRoles: allowedRoles ?? this.allowedRoles,
      selectedRole: selectedRole ?? this.selectedRole,
    );
  }

  bool get shouldSkipRoleSelection => allowedRoles.length == 1;
  UserRole? get autoSelectRole => shouldSkipRoleSelection ? allowedRoles.first : null;
}

class SecureRoleController extends StateNotifier<RoleSelectionState> {
  final AuthService _authService;
  final FlutterSecureStorage _secureStorage;

  static const String _selectedRoleKey = 'selected_role';

  SecureRoleController({
    AuthService? authService,
    FlutterSecureStorage? secureStorage,
  })  : _authService = authService ?? AuthService(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        super(const RoleSelectionState());

  Future<void> initializeWithToken() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final tokenData = await _authService.getStoredTokenData();
      if (tokenData == null) {
        throw RoleSelectionException('لم يتم العثور على بيانات المستخدم');
      }

      final allowedRoles = _parseRoles(tokenData.role);

      state = state.copyWith(
        isLoading: false,
        tokenData: tokenData,
        allowedRoles: allowedRoles,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        tokenData: null,
        allowedRoles: [],
      );
    }
  }

  List<UserRole> _parseRoles(String roleString) {
    final roles = roleString.split(',').map((r) => r.trim()).toList();
    
    return roles
        .map((roleStr) => UserRoleExtension.fromString(roleStr))
        .toList();
  }

  Future<bool> selectRole(UserRole role) async {
    try {
      if (!state.allowedRoles.contains(role)) {
        throw UnauthorizedRoleException();
      }

      state = state.copyWith(isLoading: true, error: null);

      await _secureStorage.write(key: _selectedRoleKey, value: role.value);

      state = state.copyWith(
        isLoading: false,
        selectedRole: role,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<UserRole?> getSelectedRole() async {
    try {
      final roleString = await _secureStorage.read(key: _selectedRoleKey);
      if (roleString != null) {
        return UserRoleExtension.fromString(roleString);
      }
      return null;
    } catch (e) {
      debugPrint('Error retrieving selected role: $e');
      return null;
    }
  }

  Future<void> clearSelectedRole() async {
    try {
      await _secureStorage.delete(key: _selectedRoleKey);
      state = state.copyWith(selectedRole: null);
    } catch (e) {
      debugPrint('Error clearing selected role: $e');
    }
  }

  String get userName => state.tokenData?.username ?? 'مستخدم';

  String get userStatus => state.tokenData?.status ?? 'Unknown';

  String getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'المسؤول';
      case UserRole.supervisor:
        return 'المشرف';
      case UserRole.engineer:
        return 'المهندس';
      case UserRole.sales:
        return 'المبيعات';
      case UserRole.client:
        return 'العميل';
    }
  }
}

final secureRoleControllerProvider =
    StateNotifierProvider<SecureRoleController, RoleSelectionState>(
  (ref) => SecureRoleController(),
);
