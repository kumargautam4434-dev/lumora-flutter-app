import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;

  final List<_StatCard> _stats = const [
    _StatCard(
      label: 'Study Streak',
      value: '12',
      unit: 'days',
      icon: Icons.local_fire_department_rounded,
      gradient: [Color(0xFFEC4899), Color(0xFF7C3AED)],
    ),
    _StatCard(
      label: 'Hours Today',
      value: '4.5',
      unit: 'hrs',
      icon: Icons.timer_rounded,
      gradient: [Color(0xFF3B82F6), Color(0xFF818CF8)],
    ),
    _StatCard(
      label: 'Tasks Done',
      value: '8',
      unit: 'tasks',
      icon: Icons.check_circle_rounded,
      gradient: [Color(0xFF34D399), Color(0xFF3B82F6)],
    ),
  ];

  final List<_Subject> _subjects = const [
    _Subject(name: 'Mathematics', progress: 0.75, color: Color(0xFF818CF8)),
    _Subject(name: 'Physics', progress: 0.58, color: Color(0xFF60A5FA)),
    _Subject(name: 'Literature', progress: 0.90, color: Color(0xFFEC4899)),
    _Subject(name: 'Chemistry', progress: 0.42, color: Color(0xFF34D399)),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildProgressRing()),
            SliverToBoxAdapter(child: _buildStatsRow()),
            SliverToBoxAdapter(child: _buildSubjectProgress()),
            SliverToBoxAdapter(child: _buildQuickActions()),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning ✨',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.accent.withOpacity(0.85),
                    fontWeight: FontWeight.w400,
                  ),
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.15),
                Text(
                  'Lumora',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    foreground: Paint()
                      ..shader = const LinearGradient(
                        colors: [Color(0xFFE0C3FC), Color(0xFF60A5FA)],
                      ).createShader(
                        const Rect.fromLTWH(0, 0, 200, 40),
                      ),
                  ),
                ).animate().fadeIn(delay: 180.ms).slideX(begin: -0.15),
                Text(
                  'AI Study OS',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white38,
                    fontWeight: FontWeight.w400,
                  ),
                ).animate().fadeIn(delay: 240.ms),
              ],
            ),
          ),
          GlassCard(
            padding: const EdgeInsets.all(12),
            borderRadius: 16,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.violetGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.violet.withOpacity(
                            0.3 + _pulseController.value * 0.3),
                        blurRadius: 12 + _pulseController.value * 8,
                        spreadRadius: _pulseController.value * 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                );
              },
            ),
          ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.8, 0.8)),
        ],
      ),
    );
  }

  Widget _buildProgressRing() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 62,
              lineWidth: 9,
              percent: 0.68,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '68%',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'daily',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
              progressColor: AppTheme.accent,
              backgroundColor: Colors.white.withOpacity(0.1),
              circularStrokeCap: CircularStrokeCap.round,
              animation: true,
              animationDuration: 1400,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Goal',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '6.8 of 10 hours completed',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _GlowBadge(
                    label: '🔥 On a roll! Keep it up',
                    color: AppTheme.softPink,
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.2),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: List.generate(_stats.length, (i) {
          final s = _stats[i];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: i == 0 ? 0 : 6,
                right: i == _stats.length - 1 ? 0 : 6,
              ),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(
                    vertical: 16, horizontal: 12),
                gradient: LinearGradient(
                  colors: [
                    s.gradient[0].withOpacity(0.18),
                    s.gradient[1].withOpacity(0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderColor: s.gradient[0].withOpacity(0.35),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                            colors: s.gradient),
                        boxShadow: [
                          BoxShadow(
                            color: s.gradient[0].withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                      child: Icon(s.icon,
                          color: Colors.white, size: 16),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.value,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      s.unit,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white38,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.label,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white54,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (400 + i * 80).ms).slideY(begin: 0.25),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSubjectProgress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subject Progress',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ).animate().fadeIn(delay: 550.ms),
          const SizedBox(height: 12),
          ...List.generate(_subjects.length, (i) {
            final sub = _subjects[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: sub.color,
                        boxShadow: [
                          BoxShadow(
                            color: sub.color.withOpacity(0.7),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                sub.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${(sub.progress * 100).toInt()}%',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: sub.color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: sub.progress,
                              backgroundColor:
                                  Colors.white.withOpacity(0.1),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(sub.color),
                              minHeight: 5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (600 + i * 80).ms).slideX(begin: -0.1),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ).animate().fadeIn(delay: 900.ms),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.play_circle_rounded,
                  label: 'Start Session',
                  gradient: AppTheme.violetGradient,
                  delay: 950,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.add_task_rounded,
                  label: 'Add Task',
                  gradient: AppTheme.blueGlowGradient,
                  delay: 1020,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.bar_chart_rounded,
                  label: 'Analytics',
                  gradient: AppTheme.mintGradient,
                  delay: 1090,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final int delay;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      onTap: () {},
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).scale(
          begin: const Offset(0.85, 0.85),
        );
  }
}

class _GlowBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _GlowBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withOpacity(0.18),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _StatCard {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final List<Color> gradient;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.gradient,
  });
}

class _Subject {
  final String name;
  final double progress;
  final Color color;

  const _Subject({
    required this.name,
    required this.progress,
    required this.color,
  });
}
