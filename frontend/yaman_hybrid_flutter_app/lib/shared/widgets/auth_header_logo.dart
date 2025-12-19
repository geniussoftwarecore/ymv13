import 'package:flutter/material.dart';

class AuthHeaderLogo extends StatelessWidget {
  final double? maxHeight;
  final double? maxWidth;
  final EdgeInsets padding;
  final bool isDarkMode;
  final bool responsive;

  const AuthHeaderLogo({
    this.maxHeight,
    this.maxWidth,
    this.padding = const EdgeInsets.symmetric(vertical: 16.0),
    this.isDarkMode = false,
    this.responsive = true,
    super.key,
  });

  double _getResponsiveSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 400) return 120;
    if (screenWidth < 600) return 140;
    if (screenWidth < 900) return 160;
    return 180;
  }

  @override
  Widget build(BuildContext context) {
    final size = responsive ? _getResponsiveSize(context) : (maxHeight ?? 160);

    return Hero(
      tag: 'app-logo',
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxHeight ?? size,
            maxWidth: maxWidth ?? size,
          ),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            color: isDarkMode ? Colors.white : null,
            colorBlendMode: isDarkMode ? BlendMode.lighten : null,
          ),
        ),
      ),
    );
  }
}
