import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../../core/routing/role_router.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class UserSuspendedException extends AuthException {
  UserSuspendedException() : super('تم إيقاف حسابك');
}

class UserPendingException extends AuthException {
  UserPendingException() : super('حسابك قيد المراجعة');
}

class UnauthorizedException extends AuthException {
  UnauthorizedException(super.message);
}

class NetworkException extends AuthException {
  NetworkException(super.message);
}

class AuthTokenData {
  final String role;
  final String userId;
  final String username;
  final String status;
  final List<String> permissions;
  final int issuedAt;
  final int expiresAt;

  AuthTokenData({
    required this.role,
    required this.userId,
    required this.username,
    required this.status,
    this.permissions = const [],
    required this.issuedAt,
    required this.expiresAt,
  });

  bool get isExpired {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return now > expiresAt;
  }

  factory AuthTokenData.fromJWT(String token) {
    try {
      final decodedToken = JwtDecoder.decode(token);
      
      final role = decodedToken['role'] as String? ?? 'Customer';
      final userId = decodedToken['sub'] as String? ?? decodedToken['user_id'] as String? ?? '';
      final username = decodedToken['username'] as String? ?? decodedToken['email'] as String? ?? '';
      final status = decodedToken['status'] as String? ?? 'Active';
      final permissionsList = decodedToken['permissions'] as List<dynamic>? ?? [];
      final permissions = permissionsList.map((p) => p.toString()).toList();
      final issuedAt = decodedToken['iat'] as int? ?? 0;
      final expiresAt = decodedToken['exp'] as int? ?? 0;

      return AuthTokenData(
        role: role,
        userId: userId,
        username: username,
        status: status,
        permissions: permissions,
        issuedAt: issuedAt,
        expiresAt: expiresAt,
      );
    } catch (e) {
      throw AuthException('Failed to decode token: $e');
    }
  }
}

class AuthService {
  static const String _tokenKey = 'auth_access_token';
  static const String _refreshTokenKey = 'auth_refresh_token';
  static const String _userRoleKey = 'user_role';
  static const String _userIdKey = 'user_id';
  static const String _usernameKey = 'username';

  final FlutterSecureStorage _secureStorage;

  AuthService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> saveAuthTokens({
    required String accessToken,
    required String? refreshToken,
    required AuthTokenData tokenData,
  }) async {
    try {
      await Future.wait([
        _secureStorage.write(key: _tokenKey, value: accessToken),
        if (refreshToken != null)
          _secureStorage.write(key: _refreshTokenKey, value: refreshToken),
        _secureStorage.write(key: _userRoleKey, value: tokenData.role),
        _secureStorage.write(key: _userIdKey, value: tokenData.userId),
        _secureStorage.write(key: _usernameKey, value: tokenData.username),
      ]);
    } catch (e) {
      throw AuthException('Failed to save auth tokens: $e');
    }
  }

  Future<String?> getAccessToken() async {
    try {
      return await _secureStorage.read(key: _tokenKey);
    } catch (e) {
      throw AuthException('Failed to retrieve access token: $e');
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      return await _secureStorage.read(key: _refreshTokenKey);
    } catch (e) {
      throw AuthException('Failed to retrieve refresh token: $e');
    }
  }

  Future<String?> getUserRole() async {
    try {
      return await _secureStorage.read(key: _userRoleKey);
    } catch (e) {
      throw AuthException('Failed to retrieve user role: $e');
    }
  }

  Future<AuthTokenData?> getStoredTokenData() async {
    try {
      final token = await getAccessToken();
      if (token == null) return null;
      
      try {
        return AuthTokenData.fromJWT(token);
      } catch (e) {
        await clearAuthTokens();
        return null;
      }
    } catch (e) {
      throw AuthException('Failed to get stored token data: $e');
    }
  }

  Future<bool> isTokenValid() async {
    try {
      final token = await getAccessToken();
      if (token == null) return false;
      
      try {
        final tokenData = AuthTokenData.fromJWT(token);
        return !tokenData.isExpired;
      } catch (_) {
        return false;
      }
    } catch (e) {
      throw AuthException('Failed to validate token: $e');
    }
  }

  Future<void> clearAuthTokens() async {
    try {
      await Future.wait([
        _secureStorage.delete(key: _tokenKey),
        _secureStorage.delete(key: _refreshTokenKey),
        _secureStorage.delete(key: _userRoleKey),
        _secureStorage.delete(key: _userIdKey),
        _secureStorage.delete(key: _usernameKey),
      ]);
    } catch (e) {
      throw AuthException('Failed to clear auth tokens: $e');
    }
  }

  AuthTokenData validateTokenStatus(AuthTokenData tokenData) {
    if (tokenData.status == 'Suspended') {
      throw UserSuspendedException();
    }
    if (tokenData.status == 'Pending') {
      throw UserPendingException();
    }
    return tokenData;
  }

  String getRouteByRole(String role) {
    return RoleRouter.resolveDashboardByRole(role);
  }
}
