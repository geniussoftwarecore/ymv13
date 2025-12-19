import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../auth/data/auth_service.dart';
import 'dashboard_service.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService();
});

final dashboardStatsProvider = FutureProvider.family<DashboardStats, String>((ref, role) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  final service = DashboardService(token: token);

  return switch (role.toLowerCase()) {
    'admin' => service.getAdminDashboard(),
    'supervisor' => service.getSupervisorDashboard(),
    'engineer' => service.getEngineerDashboard(),
    'sales' => service.getSalesDashboard(),
    'customer' || 'client' => service.getCustomerDashboard(),
    _ => throw DashboardException('Unknown role: $role'),
  };
});

final workOrdersSummaryProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  final service = DashboardService(token: token);
  return service.getWorkOrdersSummary();
});

final revenueStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  final service = DashboardService(token: token);
  return service.getRevenueStats();
});

final engineerPerformanceProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  final service = DashboardService(token: token);
  return service.getEngineerPerformance();
});

final activeEngineersProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  final service = DashboardService(token: token);
  return service.getActiveEngineers();
});

class DashboardCacheManager {
  static const String _cacheExpiryPrefix = 'dashboard_cache_expiry_';
  static const Duration _cacheDuration = Duration(seconds: 20);
  final FlutterSecureStorage _storage;

  DashboardCacheManager({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<bool> isCacheValid(String key) async {
    try {
      final expiryStr = await _storage.read(key: '$_cacheExpiryPrefix$key');
      if (expiryStr == null) return false;
      final expiry = DateTime.parse(expiryStr);
      return DateTime.now().isBefore(expiry);
    } catch (e) {
      return false;
    }
  }

  Future<void> setCacheExpiry(String key) async {
    final expiry = DateTime.now().add(_cacheDuration);
    await _storage.write(
      key: '$_cacheExpiryPrefix$key',
      value: expiry.toIso8601String(),
    );
  }

  Future<void> clearCache(String key) async {
    await _storage.delete(key: '$_cacheExpiryPrefix$key');
  }
}

class DashboardRefreshNotifier extends StateNotifier<bool> {
  Timer? _timer;

  DashboardRefreshNotifier() : super(false);

  void startAutoRefresh(VoidCallback onRefresh, {Duration interval = const Duration(seconds: 30)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) {
      state = !state;
      onRefresh();
    });
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}

final dashboardAutoRefreshProvider =
    StateNotifierProvider<DashboardRefreshNotifier, bool>((ref) {
  return DashboardRefreshNotifier();
});

class TokenValidationService {
  final FlutterSecureStorage _storage;

  TokenValidationService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<bool> isTokenValid() async {
    try {
      final token = await _storage.read(key: 'auth_access_token');
      if (token == null) return false;

      final tokenData = AuthTokenData.fromJWT(token);
      return !tokenData.isExpired;
    } catch (e) {
      return false;
    }
  }

  Future<AuthTokenData?> getTokenData() async {
    try {
      final token = await _storage.read(key: 'auth_access_token');
      if (token == null) return null;
      return AuthTokenData.fromJWT(token);
    } catch (e) {
      return null;
    }
  }

  Future<String?> getUserRole() async {
    try {
      final roleStr = await _storage.read(key: 'selected_role');
      return roleStr;
    } catch (e) {
      return null;
    }
  }
}

final tokenValidationProvider = Provider<TokenValidationService>((ref) {
  return TokenValidationService();
});
