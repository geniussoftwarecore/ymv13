import 'package:flutter/material.dart';

class AnimatedLogo extends StatefulWidget {
  final double maxHeight;
  final double maxWidth;
  final EdgeInsets padding;
  final AnimationType animationType;
  final bool isDarkMode;

  const AnimatedLogo({
    this.maxHeight = 160,
    this.maxWidth = 160,
    this.padding = const EdgeInsets.symmetric(vertical: 16.0),
    this.animationType = AnimationType.pulse,
    this.isDarkMode = false,
    super.key,
  });

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

enum AnimationType { pulse, rotate, bounce, combined }

class _AnimatedLogoState extends State<AnimatedLogo>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _bounceController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _rotateController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _rotateAnimation = Tween<double>(begin: 0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.linear),
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: -20).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedLogo() {
    final logoWidget = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: widget.maxHeight,
        maxWidth: widget.maxWidth,
      ),
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
        color: widget.isDarkMode ? Colors.white : null,
        colorBlendMode: widget.isDarkMode ? BlendMode.lighten : null,
      ),
    );

    switch (widget.animationType) {
      case AnimationType.pulse:
        return ScaleTransition(
          scale: _pulseAnimation,
          child: logoWidget,
        );

      case AnimationType.rotate:
        return RotationTransition(
          turns: _rotateAnimation,
          child: logoWidget,
        );

      case AnimationType.bounce:
        return AnimatedBuilder(
          animation: _bounceAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _bounceAnimation.value),
              child: child,
            );
          },
          child: logoWidget,
        );

      case AnimationType.combined:
        return RotationTransition(
          turns: _rotateAnimation,
          child: ScaleTransition(
            scale: _pulseAnimation,
            child: AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _bounceAnimation.value * 0.5),
                  child: child,
                );
              },
              child: logoWidget,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'app-logo',
      child: Padding(
        padding: widget.padding,
        child: _buildAnimatedLogo(),
      ),
    );
  }
}
