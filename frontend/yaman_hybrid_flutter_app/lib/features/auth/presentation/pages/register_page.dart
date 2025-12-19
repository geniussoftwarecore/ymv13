import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/mock/mock_auth_repository.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../../../../shared/widgets/auth_header_logo.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final passwordsNotMatchMsg = AppLocalizations.of(context)!.passwordsNotMatch;
    final registrationSuccessMsg = AppLocalizations.of(context)!.registrationSuccess;
    final registrationFailedMsg = AppLocalizations.of(context)!.registrationFailed;

    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorSnackBar(passwordsNotMatchMsg);
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final mockAuthRepository = MockAuthRepository();
      
      await mockAuthRepository.register(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
        role: 'Customer',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showSuccessSnackBar(registrationSuccessMsg);

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        final email = _emailController.text.trim();
        context.go('/otp-verification?email=$email');
      }
    } on MockAuthException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar(e.toString());
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('$registrationFailedMsg: $e');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isRTL = locale.isRTL;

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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: isRTL
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: const LanguageToggleButton(),
                            ),

                            const SizedBox(height: 16),

                            const AuthHeaderLogo(
                              maxHeight: 140,
                              maxWidth: 140,
                            ),

                            const SizedBox(height: 20),

                            Text(
                              AppLocalizations.of(context)!.createNewAccount,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                            ),

                            const SizedBox(height: 32),

                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  CustomTextField(
                                    controller: _fullNameController,
                                    labelText: AppLocalizations.of(context)!.fullName,
                                    prefixIcon: Icons.person_outline,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return AppLocalizations.of(context)!.fullNameRequired;
                                      }
                                      if (value.length < 3) {
                                        return AppLocalizations.of(context)!.fullNameMinLength;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 16),

                                  CustomTextField(
                                    controller: _emailController,
                                    labelText: AppLocalizations.of(context)!.email,
                                    prefixIcon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return AppLocalizations.of(context)!.emailRequired;
                                      }
                                      if (!value.contains('@')) {
                                        return AppLocalizations.of(context)!.emailInvalid;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 16),

                                  CustomTextField(
                                    controller: _phoneController,
                                    labelText: AppLocalizations.of(context)!.phone,
                                    prefixIcon: Icons.phone_outlined,
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return AppLocalizations.of(context)!.phoneRequired;
                                      }
                                      if (value.length < 9) {
                                        return AppLocalizations.of(context)!.phoneInvalid;
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 16),

                                  CustomTextField(
                                    controller: _usernameController,
                                    labelText: AppLocalizations.of(context)!.username,
                                    prefixIcon: Icons.person_outline,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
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
                                    textInputAction: TextInputAction.next,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword =
                                              !_obscurePassword;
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
                                  ),

                                  const SizedBox(height: 16),

                                  CustomTextField(
                                    controller: _confirmPasswordController,
                                    labelText: AppLocalizations.of(context)!.confirmPassword,
                                    prefixIcon: Icons.lock_outline,
                                    obscureText: _obscureConfirmPassword,
                                    textInputAction: TextInputAction.done,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureConfirmPassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        });
                                      },
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return AppLocalizations.of(context)!.passwordConfirmRequired;
                                      }
                                      if (value.length < 6) {
                                        return AppLocalizations.of(context)!.passwordMinLength;
                                      }
                                      return null;
                                    },
                                    onSubmitted: (_) => _handleRegister(),
                                  ),

                                  const SizedBox(height: 24),

                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed:
                                          _isLoading ? null : _handleRegister,
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            )
                                          : Text(AppLocalizations.of(context)!.registerTitle),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.alreadyHaveAccount,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          context.go('/login');
                                        },
                                        child: Text(AppLocalizations.of(context)!.login),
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
