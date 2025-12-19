import 'package:flutter/material.dart';

class ResponsiveLogo extends StatelessWidget {
  final bool isDarkMode;
  final double? customSize;
  final EdgeInsets padding;
  final BoxFit fit;

  const ResponsiveLogo({
    this.isDarkMode = false,
    this.customSize,
    this.padding = const EdgeInsets.all(0),
    this.fit = BoxFit.contain,
    super.key,
  });

  double _getLogoSize(BuildContext context, double screenWidth) {
    if (customSize != null) return customSize!;
    if (screenWidth < 400) return 80;
    if (screenWidth < 600) return 120;
    if (screenWidth < 900) return 160;
    return 200;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = _getLogoSize(context, constraints.maxWidth);

        return Padding(
          padding: padding,
          child: SizedBox(
            width: size,
            height: size,
            child: Image.asset(
              'assets/images/logo.png',
              fit: fit,
              color: isDarkMode ? Colors.white : null,
              colorBlendMode: isDarkMode ? BlendMode.lighten : null,
            ),
          ),
        );
      },
    );
  }
}
