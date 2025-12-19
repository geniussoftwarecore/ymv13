import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/user_role.dart';

const String _selectedRoleKey = 'selected_role';

final roleProvider = StateNotifierProvider<RoleNotifier, UserRole?>((ref) {
  return RoleNotifier();
});

class RoleNotifier extends StateNotifier<UserRole?> {
  final FlutterSecureStorage _secureStorage;

  RoleNotifier({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        super(null) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final roleString = await _secureStorage.read(key: _selectedRoleKey);

      if (roleString != null) {
        state = UserRoleExtension.fromString(roleString);
      }
    } catch (e) {
      debugPrint('❌ Error loading role: $e');
    }
  }

  Future<bool> setRole(UserRole role) async {
    try {
      await _secureStorage.write(key: _selectedRoleKey, value: role.value);
      state = role;
      return true;
    } catch (e) {
      debugPrint('❌ Error saving role: $e');
      return false;
    }
  }

  Future<void> clearRole() async {
    try {
      await _secureStorage.delete(key: _selectedRoleKey);
      state = null;
    } catch (e) {
      debugPrint('❌ Error clearing role: $e');
    }
  }

  bool get hasSelectedRole => state != null;
}
