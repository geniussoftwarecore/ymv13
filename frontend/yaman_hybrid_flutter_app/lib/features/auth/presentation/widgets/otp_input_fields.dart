import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputFields extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;
  final VoidCallback onCompleted;
  final Color activeColor;
  final Color inactiveColor;
  final Color errorColor;
  final bool showError;

  const OtpInputFields({
    super.key,
    this.length = 6,
    required this.onChanged,
    required this.onCompleted,
    this.activeColor = const Color(0xFF2DBE64),
    this.inactiveColor = const Color(0xFFE8E8E8),
    this.errorColor = const Color(0xFFFF6B6B),
    this.showError = false,
  });

  @override
  State<OtpInputFields> createState() => OtpInputFieldsState();

  void clear(GlobalKey<OtpInputFieldsState> key) {
    key.currentState?.clear();
  }
}

class OtpInputFieldsState extends State<OtpInputFields>
    with SingleTickerProviderStateMixin {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  late AnimationController _shakeController;
  late Animation<Offset> _shakeAnimation;
  String _otp = '';

  @override
  void initState() {
    super.initState();
    _controllers =
        List.generate(widget.length, (index) => TextEditingController());
    _focusNodes = List.generate(widget.length, (index) => FocusNode());

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _shakeAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(0.1, 0))
        .animate(CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn));

    for (int i = 0; i < widget.length; i++) {
      _controllers[i].addListener(() => _updateOtp());
    }
  }

  @override
  void didUpdateWidget(OtpInputFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showError && !oldWidget.showError) {
      triggerShakeAnimation();
    }
  }

  void triggerShakeAnimation() {
    _shakeController.forward().then((_) {
      _shakeController.reverse();
    });
  }

  void _updateOtp() {
    _otp = _controllers.map((c) => c.text).join();
    widget.onChanged(_otp);

    if (_otp.length == widget.length) {
      widget.onCompleted();
    }
  }

  void _moveFocus(int index) {
    if (index < widget.length - 1 &&
        _controllers[index].text.isNotEmpty) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    } else if (index > 0 && _controllers[index].text.isEmpty) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }
  }

  void clear() {
    for (var controller in _controllers) {
      controller.clear();
    }
    _otp = '';
    widget.onChanged(_otp);
  }

  String getOtp() => _otp;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return SlideTransition(
      position: _shakeAnimation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(widget.length, (index) {
          final displayIndex = isRtl ? widget.length - 1 - index : index;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              width: 50,
              height: 60,
              child: TextField(
                controller: _controllers[displayIndex],
                focusNode: _focusNodes[displayIndex],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (value) {
                  _moveFocus(displayIndex);
                },
                decoration: InputDecoration(
                  counterText: '',
                  hintText: widget.length == 6 ? '0' : '',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: widget.showError
                          ? widget.errorColor
                          : widget.inactiveColor,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: widget.showError
                          ? widget.errorColor
                          : widget.inactiveColor,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: widget.showError
                          ? widget.errorColor
                          : widget.activeColor,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
