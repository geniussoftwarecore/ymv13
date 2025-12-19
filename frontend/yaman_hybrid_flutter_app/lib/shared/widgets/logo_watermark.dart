import 'package:flutter/material.dart';

class LogoWatermark extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final double opacity;
  final EdgeInsets padding;
  final bool isDarkMode;

  const LogoWatermark({
    this.alignment = Alignment.bottomRight,
    this.size = 80,
    this.opacity = 0.15,
    this.padding = const EdgeInsets.all(16),
    this.isDarkMode = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: padding,
          child: Opacity(
            opacity: opacity,
            child: SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                color: isDarkMode ? Colors.white : Colors.black,
                colorBlendMode: BlendMode.multiply,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
