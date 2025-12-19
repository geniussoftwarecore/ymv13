import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock/mock_auth_repository.dart';
import 'auth_service.dart';

class LoginAttempt {
  final DateTime timestamp;
  final bool success;

  LoginAttempt({
    required this.timestamp,
    required this.success,
  });
}

class AuthControllerState {
  final bool isLoading;
  final String? error;
  final AuthTokenData? tokenData;
  final int failedAttempts;
  final DateTime? lockedUntil;

  const AuthControllerState({
    this.isLoading = false,
    this.error,
    this.tokenData,
    this.failedAttempts = 0,
    this.lockedUntil,
  });

  AuthControllerState copyWith({
    bool? isLoading,
    String? error,
    AuthTokenData? tokenData,
    int? failedAttempts,
    DateTime? lockedUntil,
  }) {
    return AuthControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      tokenData: tokenData ?? this.tokenData,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: lockedUntil ?? this.lockedUntil,
    );
  }

  bool get isLockedOut {
    if (lockedUntil == null) return false;
    return DateTime.now().isBefore(lockedUntil!);
  }

  int get secondsUntilUnlock {
    if (!isLockedOut) return 0;
    return lockedUntil!.difference(DateTime.now()).inSeconds;
  }
}

class AuthController extends StateNotifier<AuthControllerState> {
  final AuthService _authService;
  final MockAuthRepository _mockAuthRepository;

  static const int maxLoginAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 15);
  static const Duration delayAfterFailure = Duration(seconds: 2);

  final List<LoginAttempt> _loginAttempts = [];

  AuthController({
    AuthService? authService,
    MockAuthRepository? mockAuthRepository,
  })  : _authService = authService ?? AuthService(),
        _mockAuthRepository = mockAuthRepository ?? MockAuthRepository(),
        super(const AuthControllerState());

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    if (state.isLockedOut) {
      state = state.copyWith(
        error: 'حسابك مقفل مؤقتاً. حاول بعد ${state.secondsUntilUnlock} ثانية.',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await Future.delayed(delayAfterFailure);

      final mockUser = await _mockAuthRepository.login(username, password);

      final tokenData = AuthTokenData(
        role: mockUser.role,
        userId: mockUser.id.toString(),
        username: mockUser.username,
        status: mockUser.status,
        permissions: mockUser.permissions,
        issuedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        expiresAt: (DateTime.now().add(const Duration(hours: 24))).millisecondsSinceEpoch ~/ 1000,
      );

      _authService.validateTokenStatus(tokenData);

      await _authService.saveAuthTokens(
        accessToken: mockUser.token,
        refreshToken: null,
        tokenData: tokenData,
      );

      _loginAttempts.clear();

      state = state.copyWith(
        isLoading: false,
        tokenData: tokenData,
        failedAttempts: 0,
        lockedUntil: null,
      );

      return true;
    } on UserSuspendedException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } on UserPendingException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } on MockAuthException catch (_) {
      _recordFailedAttempt();
      state = state.copyWith(
        isLoading: false,
        error: 'بيانات الدخول غير صحيحة',
        failedAttempts: _loginAttempts.where((a) => !a.success).length,
        lockedUntil: state.isLockedOut ? state.lockedUntil : null,
      );
      return false;
    } catch (e) {
      _recordFailedAttempt();
      state = state.copyWith(
        isLoading: false,
        error: 'خطأ في تسجيل الدخول: $e',
        failedAttempts: _loginAttempts.where((a) => !a.success).length,
      );
      return false;
    }
  }

  void _recordFailedAttempt() {
    _loginAttempts.add(LoginAttempt(
      timestamp: DateTime.now(),
      success: false,
    ));

    final failedCount = _loginAttempts.where((a) => !a.success).length;
    if (failedCount >= maxLoginAttempts) {
      final lockedUntil = DateTime.now().add(lockoutDuration);
      state = state.copyWith(
        lockedUntil: lockedUntil,
        failedAttempts: failedCount,
        error: 'لقد تجاوزت عدد محاولات الدخول المسموحة. حاول بعد 15 دقيقة.',
      );
    }
  }

  Future<AuthTokenData?> restoreSession() async {
    try {
      final tokenData = await _authService.getStoredTokenData();
      if (tokenData != null && !tokenData.isExpired) {
        state = state.copyWith(tokenData: tokenData);
        return tokenData;
      }
      return null;
    } catch (e) {
      debugPrint('Error restoring session: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _authService.clearAuthTokens();
      state = state.copyWith(
        tokenData: null,
        error: null,
        failedAttempts: 0,
        lockedUntil: null,
      );
      _loginAttempts.clear();
    } catch (e) {
      debugPrint('Error during logout: $e');
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthControllerState>(
  (ref) => AuthController(),
);
