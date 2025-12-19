import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:connectivity_plus/connectivity_plus.dart' show Connectivity, ConnectivityResult;

import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../../../../shared/widgets/auth_header_logo.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/services/local_auth_storage.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/routing/role_router.dart';
import '../../../auth/data/auth_controller.dart';
import '../../../auth/data/auth_service.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _obscurePassword = true;
  bool _isBiometricAvailable = false;
  bool _isConnected = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _lockoutTimer;

  final _biometricService = BiometricService();
  final _localAuthStorage = LocalAuthStorage();
  final Connectivity _connectivity = Connectivity();
  StreamSubscription? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeAuth();
    _checkConnectivity();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
  }

  Future<void> _initializeAuth() async {
    try {
      await _localAuthStorage.initialize();

      final biometricAvailable = await _biometricService.canCheckBiometrics();

      if (mounted) {
        setState(() {
          _isBiometricAvailable = biometricAvailable;
        });
      }
    } catch (e) {
      debugPrint('خطأ في تهيئة المصادقة: $e');
    }
  }

  void _checkConnectivity() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((dynamic result) {
      if (mounted) {
        setState(() {
          try {
            if (result is List) {
              _isConnected = !(result as List<ConnectivityResult>).contains(
                ConnectivityResult.none,
              );
            } else {
              _isConnected = result != ConnectivityResult.none;
            }
          } catch (e) {
            debugPrint('خطأ في التحقق من الاتصال: $e');
            _isConnected = true;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _connectivitySubscription?.cancel();
    _lockoutTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authController = ref.read(authControllerProvider.notifier);
    final authState = ref.read(authControllerProvider);

    if (authState.isLockedOut) {
      if (mounted) {
        _showErrorDialog(
          'خطأ',
          'حسابك مقفل مؤقتاً. حاول بعد ${authState.secondsUntilUnlock} ثانية.',
        );
      }
      return;
    }

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    final success = await authController.login(
      username: username,
      password: password,
    );

    if (!mounted) return;

    final newAuthState = ref.read(authControllerProvider);

    if (success && newAuthState.tokenData != null) {
      if (_rememberMe) {
        final sessionData = LocalSessionData(
          username: username,
          password: password,
          email: newAuthState.tokenData!.username,
          userId: newAuthState.tokenData!.userId,
          authToken: '',
          role: newAuthState.tokenData!.role,
          lastLoginTime: DateTime.now(),
          useBiometric: false,
        );
        await _localAuthStorage.saveSessionData(sessionData);
      }

      if (mounted) {
        _navigateByRole(newAuthState.tokenData!);
      }
    } else {
      final error = newAuthState.error ?? 'فشل تسجيل الدخول';
      if (mounted) {
        _showErrorDialog('خطأ', error);
      }
    }
  }

  void _navigateByRole(AuthTokenData tokenData) {
    final role = tokenData.role;

    if (RoleRouter.isMultiRoleString(role)) {
      context.go(AppRoutes.roleSelection);
    } else {
      final dashboard = RoleRouter.resolveDashboardByRole(role);
      context.go(dashboard);
    }
  }

  Future<void> _handleBiometricLogin() async {
    try {
      final localizations = AppLocalizations.of(context);
      final sessionData = await _localAuthStorage.getSessionData();
      if (sessionData == null) {
        if (mounted) {
          _showErrorDialog(
            'خطأ',
            localizations!.noStoredAccountBiometric,
          );
        }
        return;
      }

      final authenticated = await _biometricService.authenticate(
        localizedReason: localizations!.biometricReason,
      );

      if (authenticated) {
        if (!mounted) return;
        
        final authController = ref.read(authControllerProvider.notifier);
        final success = await authController.login(
          username: sessionData.username,
          password: sessionData.password,
        );

        if (!mounted) return;

        if (success) {
          final authState = ref.read(authControllerProvider);
          if (authState.tokenData != null) {
            _navigateByRole(authState.tokenData!);
          }
        } else {
          final authState = ref.read(authControllerProvider);
          if (mounted) {
            _showErrorDialog(
              'خطأ',
              authState.error ?? 'فشلت المصادقة البيومترية',
            );
          }
        }
      }
    } on BiometricUserCanceledException {
      debugPrint('تم إلغاء المصادقة');
    } on BiometricLockedException {
      if (mounted) {
        _showErrorDialog(
          'تنبيه',
          AppLocalizations.of(context)!.biometricLocked,
        );
      }
    } on BiometricNotEnrolledException {
      if (mounted) {
        _showErrorDialog(
          'خطأ',
          AppLocalizations.of(context)!.biometricNotEnrolled,
        );
      }
    } on BiometricNotAvailableException {
      if (mounted) {
        _showErrorDialog(
          'خطأ',
          AppLocalizations.of(context)!.biometricNotAvailable,
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(
          'خطأ',
          '${AppLocalizations.of(context)!.biometricFailed}: $e',
        );
      }
    }
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.forgotPasswordTitle),
        content: Text(AppLocalizations.of(context)!.forgotPasswordDisabled),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.ok),
          )
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isRTL = locale.isRTL;
    final authState = ref.watch(authControllerProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                Theme.of(context).colorScheme.surface,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: isRTL ? Alignment.centerLeft : Alignment.centerRight,
                              child: const LanguageToggleButton(),
                            ),

                            const SizedBox(height: 16),

                            const AuthHeaderLogo(
                              maxHeight: 160,
                              maxWidth: 160,
                            ),

                            const SizedBox(height: 24),

                            Text(
                              AppLocalizations.of(context)!.welcome,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),

                            const SizedBox(height: 32),

                            if (!_isConnected)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: const BoxDecoration(
                                  color: Color.fromARGB(51, 255, 152, 0),
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                  border: Border(
                                    top: BorderSide(color: Colors.orange, width: 1),
                                    bottom: BorderSide(color: Colors.orange, width: 1),
                                    left: BorderSide(color: Colors.orange, width: 1),
                                    right: BorderSide(color: Colors.orange, width: 1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.wifi_off, color: Colors.orange, size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        AppLocalizations.of(context)!.noInternet,
                                        style: const TextStyle(color: Colors.orange, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            if (!_isConnected) const SizedBox(height: 16),

                            if (authState.isLockedOut)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.1),
                                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                                  border: Border.all(color: Colors.red, width: 1),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.lock, color: Colors.red, size: 18),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'حسابك مقفل مؤقتاً. حاول بعد ${authState.secondsUntilUnlock} ثانية.',
                                        style: const TextStyle(color: Colors.red, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            if (authState.isLockedOut) const SizedBox(height: 16),

                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  CustomTextField(
                                    controller: _usernameController,
                                    labelText: AppLocalizations.of(context)!.username,
                                    prefixIcon: Icons.person_outline,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                    enabled: !authState.isLoading && !authState.isLockedOut,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return AppLocalizations.of(context)!.usernameRequired;
                                      }
                                      if (value.length < 3) {
                                        return AppLocalizations.of(context)!.usernameMinLength;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 16),

                                  CustomTextField(
                                    controller: _passwordController,
                                    labelText: AppLocalizations.of(context)!.password,
                                    prefixIcon: Icons.lock_outline,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    enabled: !authState.isLoading && !authState.isLockedOut,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return AppLocalizations.of(context)!.passwordRequired;
                                      }
                                      if (value.length < 6) {
                                        return AppLocalizations.of(context)!.passwordMinLength;
                                      }
                                      return null;
                                    },
                                    onSubmitted: (_) => _handleLogin(),
                                  ),

                                  const SizedBox(height: 16),

                                  Row(
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: authState.isLoading || authState.isLockedOut
                                            ? null
                                            : (value) {
                                                setState(() {
                                                  _rememberMe = value ?? false;
                                                });
                                              },
                                      ),
                                      Expanded(
                                        child: Text(
                                          AppLocalizations.of(context)!.rememberMe,
                                          style: Theme.of(context).textTheme.bodyMedium,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Flexible(
                                        child: TextButton(
                                          onPressed: authState.isLoading ? null : _showForgotPasswordDialog,
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Text(
                                            AppLocalizations.of(context)!.forgotPassword,
                                            style: const TextStyle(color: Colors.blue, fontSize: 12),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 24),

                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed: (authState.isLoading || authState.isLockedOut) ? null : _handleLogin,
                                      child: authState.isLoading
                                          ? Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor: AlwaysStoppedAnimation<Color>(
                                                      Colors.white,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                const Text('جاري تسجيل الدخول...'),
                                              ],
                                            )
                                          : Text(AppLocalizations.of(context)!.login),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  Row(
                                    children: [
                                      const Expanded(child: Divider(thickness: 1)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        child: Text(
                                          AppLocalizations.of(context)!.or,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ),
                                      const Expanded(child: Divider(thickness: 1)),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  if (_isBiometricAvailable) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: OutlinedButton.icon(
                                        onPressed: (authState.isLoading || authState.isLockedOut)
                                            ? null
                                            : _handleBiometricLogin,
                                        icon: const Icon(Icons.fingerprint),
                                        label: Text(AppLocalizations.of(context)!.loginWithBiometric),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],

                                  const SizedBox(height: 24),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.noAccount,
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                      TextButton(
                                        onPressed: authState.isLoading ? null : () {
                                          context.go('/register');
                                        },
                                        child: Text(AppLocalizations.of(context)!.register),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
