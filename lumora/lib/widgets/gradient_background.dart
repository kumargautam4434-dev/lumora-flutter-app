import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: AppTheme.bgGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Top-left violet orb
          const Positioned(
            top: -100,
            left: -80,
            child: GlowOrb(color: AppTheme.violet, size: 320),
          ),
          // Top-right indigo orb
          const Positioned(
            top: 180,
            right: -100,
            child: GlowOrb(color: AppTheme.indigo, size: 280),
          ),
          // Bottom-left blue orb
          const Positioned(
            bottom: 80,
            left: -60,
            child: GlowOrb(color: AppTheme.accent, size: 240),
          ),
          // Bottom-right pink orb
          const Positioned(
            bottom: -60,
            right: -40,
            child: GlowOrb(color: AppTheme.softPink, size: 200),
          ),
          child,
        ],
      ),
    );
  }
}
