import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../role_selection/data/models/role_model.dart';
import '../../../role_selection/data/providers/mock_role_data_provider.dart';

const String _selectedRoleKey = 'selected_role';
const String _selectedRoleIdKey = 'selected_role_id';

final roleSelectionProvider =
    StateNotifierProvider<RoleSelectionNotifier, RoleSelectionState>((ref) {
  return RoleSelectionNotifier();
});

final availableRolesProvider = Provider<List<RoleModel>>((ref) {
  return MockRoleDataProvider.getAllRoles();
});

final selectedRoleProvider = StateProvider<RoleModel?>((ref) {
  return null;
});

class RoleSelectionState {
  final RoleModel? selectedRole;
  final bool isLoading;
  final String? errorMessage;
  final bool isRolePersisted;

  const RoleSelectionState({
    this.selectedRole,
    this.isLoading = false,
    this.errorMessage,
    this.isRolePersisted = false,
  });

  RoleSelectionState copyWith({
    RoleModel? selectedRole,
    bool? isLoading,
    String? errorMessage,
    bool? isRolePersisted,
  }) {
    return RoleSelectionState(
      selectedRole: selectedRole ?? this.selectedRole,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isRolePersisted: isRolePersisted ?? this.isRolePersisted,
    );
  }

  bool get hasSelectedRole => selectedRole != null;
}

class RoleSelectionNotifier extends StateNotifier<RoleSelectionState> {
  RoleSelectionNotifier() : super(const RoleSelectionState()) {
    _loadPersistedRole();
  }

  Future<void> _loadPersistedRole() async {
    try {
      state = state.copyWith(isLoading: true);

      final prefs = await SharedPreferences.getInstance();
      final roleCode = prefs.getString(_selectedRoleKey);

      if (roleCode != null) {
        final role = MockRoleDataProvider.getRoleByCode(roleCode);
        if (role != null) {
          state = state.copyWith(
            selectedRole: role,
            isLoading: false,
            isRolePersisted: true,
          );
          return;
        }
      }

      state = state.copyWith(isLoading: false);
    } catch (e) {
      debugPrint('❌ Error loading persisted role: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load saved role',
      );
    }
  }

  Future<bool> selectRole(RoleModel role) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectedRoleKey, role.roleCode);
      await prefs.setString(_selectedRoleIdKey, role.id);

      state = state.copyWith(
        selectedRole: role,
        isLoading: false,
        isRolePersisted: true,
      );

      return true;
    } catch (e) {
      debugPrint('❌ Error selecting role: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to save role selection',
      );
      return false;
    }
  }

  Future<void> clearRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_selectedRoleKey);
      await prefs.remove(_selectedRoleIdKey);

      state = const RoleSelectionState(isRolePersisted: false);
    } catch (e) {
      debugPrint('❌ Error clearing role: $e');
    }
  }

  String? getSelectedRoleCode() {
    return state.selectedRole?.roleCode;
  }

  bool hasPermission(String permission) {
    return state.selectedRole?.hasPermission(permission) ?? false;
  }
}
