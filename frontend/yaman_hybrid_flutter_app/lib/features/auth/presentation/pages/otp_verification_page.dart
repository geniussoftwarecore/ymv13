import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../widgets/otp_input_fields.dart';

class OtpVerificationPage extends ConsumerStatefulWidget {
  final String email;

  const OtpVerificationPage({
    super.key,
    required this.email,
  });

  @override
  ConsumerState<OtpVerificationPage> createState() =>
      _OtpVerificationPageState();
}

class _OtpVerificationPageState extends ConsumerState<OtpVerificationPage>
    with TickerProviderStateMixin {
  late GlobalKey<OtpInputFieldsState> _otpKey;
  late AnimationController _fadeController;
  late AnimationController _slideController;

  String _enteredOtp = '';
  bool _isLoading = false;
  bool _showError = false;
  String _errorMessage = '';
  int _remainingSeconds = 60;
  bool _canResend = false;
  late AnimationController _timerController;

  final String _correctOtp = '123456';

  @override
  void initState() {
    super.initState();
    _otpKey = GlobalKey<OtpInputFieldsState>();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _timerController = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    );

    _fadeController.forward();
    _slideController.forward();
    _startTimer();
  }

  void _startTimer() {
    _timerController.reset();
    _remainingSeconds = 60;
    _canResend = false;

    _timerController.addListener(() {
      setState(() {
        _remainingSeconds = (60 * (1 - _timerController.value)).toInt();
        if (_remainingSeconds <= 0) {
          _canResend = true;
          _timerController.stop();
        }
      });
    });

    _timerController.forward();
  }

  void _handleVerify() async {
    if (_enteredOtp.length != 6) {
      _showErrorMessage('Please enter a valid 6-digit code');
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _showError = false;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    if (_enteredOtp == _correctOtp) {
      if (mounted) {
        _showSuccessMessage('Verification successful!');
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          context.go('/dashboard');
        }
      }
    } else {
      if (mounted) {
        _showErrorMessage('Invalid code. Please try again');
        _otpKey.currentState?.clear();
        _enteredOtp = '';
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleResend() async {
    setState(() {
      _isLoading = true;
      _showError = false;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      _showSuccessMessage('New code sent to ${widget.email}');
      _otpKey.currentState?.clear();
      _enteredOtp = '';
      _startTimer();
    }
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
      _showError = true;
    });

    _otpKey.currentState?.triggerShakeAnimation();
    _otpKey.currentState?.clear();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showError = false;
        });
      }
    });
  }

  void _showSuccessMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF2DBE64),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isRtl = locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: const [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: LanguageToggleButton(showText: false),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeController,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.08),
                SlideTransition(
                  position: Tween<Offset>(
                    begin: isRtl ? const Offset(1, 0) : const Offset(-1, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _slideController,
                    curve: Curves.easeOutCubic,
                  )),
                  child: Column(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.otpTitle,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context)!.otpSubtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.06),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: OtpInputFields(
                    key: _otpKey,
                    length: 6,
                    onChanged: (otp) {
                      _enteredOtp = otp;
                    },
                    onCompleted: () {},
                    activeColor: const Color(0xFF2DBE64),
                    inactiveColor: const Color(0xFFE8E8E8),
                    errorColor: const Color(0xFFFF6B6B),
                    showError: _showError,
                  ),
                ),
                if (_showError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleVerify,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2DBE64),
                      disabledBackgroundColor: const Color(0xFF2DBE64)
                          .withValues(alpha: 0.5),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: SizedBox(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : Text(
                            AppLocalizations.of(context)!.verifyCode,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                if (!_canResend)
                  Text(
                    AppLocalizations.of(context)!.resendIn(_remainingSeconds),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _handleResend,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF2DBE64),
                          width: 2,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.resendCode,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2DBE64),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Email: ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      widget.email,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
