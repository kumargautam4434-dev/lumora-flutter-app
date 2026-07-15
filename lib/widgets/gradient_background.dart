import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

/// Full-screen cosmic background with static glow orbs.
/// The orbs are wrapped in a single RepaintBoundary so the GPU
/// never re-rasterises them during scroll or state changes.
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
          // All orbs in one RepaintBoundary — painted once, cached forever
          RepaintBoundary(
            child: Stack(
              children: const [
                Positioned(
                  top: -100,
                  left: -80,
                  child: GlowOrb(color: AppTheme.violet, size: 320),
                ),
                Positioned(
                  top: 200,
                  right: -100,
                  child: GlowOrb(color: AppTheme.indigo, size: 280),
                ),
                Positioned(
                  bottom: 120,
                  left: -60,
                  child: GlowOrb(color: AppTheme.accent, size: 240),
                ),
                Positioned(
                  bottom: -60,
                  right: -40,
                  child: GlowOrb(color: AppTheme.softPink, size: 200),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
