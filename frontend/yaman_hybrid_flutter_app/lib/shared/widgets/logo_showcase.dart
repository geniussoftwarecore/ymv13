import 'package:flutter/material.dart';
import 'animated_logo.dart';
import 'auth_header_logo.dart';
import 'responsive_logo.dart';
import 'logo_watermark.dart';

class LogoShowcase extends StatelessWidget {
  const LogoShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Logo Showcase')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: 'Animated Logo - Pulse',
              child: Center(
                child: AnimatedLogo(
                  maxHeight: 150,
                  maxWidth: 150,
                  animationType: AnimationType.pulse,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Animated Logo - Rotate',
              child: Center(
                child: AnimatedLogo(
                  maxHeight: 150,
                  maxWidth: 150,
                  animationType: AnimationType.rotate,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Animated Logo - Bounce',
              child: Center(
                child: AnimatedLogo(
                  maxHeight: 150,
                  maxWidth: 150,
                  animationType: AnimationType.bounce,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Animated Logo - Combined',
              child: Center(
                child: AnimatedLogo(
                  maxHeight: 150,
                  maxWidth: 150,
                  animationType: AnimationType.combined,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Auth Header Logo - Responsive',
              child: Center(
                child: AuthHeaderLogo(
                  responsive: true,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Auth Header Logo - Dark Mode',
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey[900],
                child: const Center(
                  child: AuthHeaderLogo(
                    maxHeight: 140,
                    maxWidth: 140,
                    isDarkMode: true,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Responsive Logo - Dynamic Sizing',
              child: const ResponsiveLogo(
                padding: EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Logo Watermark Demo',
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Content with Logo Watermark',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'This demonstrates how the logo watermark appears in the background without interfering with the content.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    LogoWatermark(
                      alignment: Alignment.bottomRight,
                      size: 100,
                      opacity: 0.1,
                      padding: const EdgeInsets.all(16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
