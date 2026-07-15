import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../providers/task_provider.dart';
import '../providers/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/task_form_sheet.dart';
import '../widgets/project_form_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: SafeArea(
        child: Consumer2<TaskProvider, ProjectProvider>(
          builder: (context, taskProv, projProv, _) {
            final total = taskProv.totalToday();
            final done = taskProv.completedToday();
            final streakDays = taskProv.streak();
            final projects = projProv.allProjects;
            final todayTasks = taskProv.tasksForDate(DateTime.now());

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Header()),
                SliverToBoxAdapter(
                  child: _SummaryCard(
                    total: total,
                    done: done,
                    streak: streakDays,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _QuickActions(context: context),
                ),
                if (projects.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _WorkflowsSection(
                      projects: projects,
                      taskProv: taskProv,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: _TodaySection(
                    tasks: todayTasks,
                    taskProv: taskProv,
                    context: context,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 110)),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting ✨',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.accent.withOpacity(0.85),
                  ),
                ).animate().fadeIn(delay: 80.ms),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFE0C3FC), Color(0xFF60A5FA)],
                  ).createShader(bounds),
                  child: Text(
                    'Lumora',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ).animate().fadeIn(delay: 150.ms),
                Text(
                  'AI Study OS',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: Colors.white38),
                ).animate().fadeIn(delay: 200.ms),
              ],
            ),
          ),
          GlassCard(
            padding: const EdgeInsets.all(12),
            borderRadius: 16,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.violetGradient,
              ),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 22),
            ),
          ).animate().fadeIn(delay: 260.ms).scale(
              begin: const Offset(0.8, 0.8), duration: 350.ms),
        ],
      ),
    );
  }
}

// ── Summary card ────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final int total;
  final int done;
  final int streak;

  const _SummaryCard(
      {required this.total, required this.done, required this.streak});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: GlassCard(
        padding: const EdgeInsets.all(22),
        child: total == 0
            ? _emptyDay()
            : Row(
                children: [
                  CircularPercentIndicator(
                    radius: 58,
                    lineWidth: 8,
                    percent: pct,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(pct * 100).toInt()}%',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text('today',
                            style: GoogleFonts.poppins(
                                fontSize: 10, color: Colors.white38)),
                      ],
                    ),
                    progressColor: AppTheme.accent,
                    backgroundColor: Colors.white.withOpacity(0.10),
                    circularStrokeCap: CircularStrokeCap.round,
                    animation: true,
                    animationDuration: 900,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$done / $total tasks done',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _badge(
                          streak == 0
                              ? '📅 Start your streak today!'
                              : '🔥 $streak-day streak',
                          streak == 0
                              ? AppTheme.accent
                              : AppTheme.softPink,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ).animate().fadeIn(delay: 320.ms).slideY(begin: 0.2),
    );
  }

  Widget _emptyDay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('No tasks today',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
        const SizedBox(height: 4),
        Text('Add tasks in the Planner to track your progress.',
            style: GoogleFonts.poppins(
                fontSize: 13, color: Colors.white38)),
      ],
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withOpacity(0.16),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500)),
    );
  }
}

// ── Quick actions ────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  final BuildContext context;
  const _QuickActions({required this.context});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: _ActionBtn(
              icon: Icons.add_task_rounded,
              label: 'Add Task',
              gradient: AppTheme.violetGradient,
              onTap: () => showTaskForm(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionBtn(
              icon: Icons.create_new_folder_rounded,
              label: 'New Workflow',
              gradient: AppTheme.blueGlowGradient,
              onTap: () => showProjectForm(context),
            ),
          ),
        ],
      ).animate().fadeIn(delay: 400.ms),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70)),
        ],
      ),
    );
  }
}

// ── Workflows section ────────────────────────────────────────────────────────

class _WorkflowsSection extends StatelessWidget {
  final List projects;
  final TaskProvider taskProv;

  const _WorkflowsSection(
      {required this.projects, required this.taskProv});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My Workflows',
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white))
              .animate()
              .fadeIn(delay: 460.ms),
          const SizedBox(height: 12),
          ...projects.map((p) {
            final rate = taskProv.projectCompletionRate(p.name);
            final total =
                taskProv.tasksForProject(p.name).length;
            final color = Color(p.colorValue);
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
                        color: color,
                        boxShadow: [
                          BoxShadow(
                              color: color.withOpacity(0.7),
                              blurRadius: 8,
                              spreadRadius: 1)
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
                              Text(p.name,
                                  style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white)),
                              Text(
                                total == 0
                                    ? 'No tasks'
                                    : '${(rate * 100).toInt()}%',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: total == 0
                                        ? Colors.white30
                                        : color,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          if (total > 0) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: rate,
                                backgroundColor:
                                    Colors.white.withOpacity(0.10),
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                                minHeight: 5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 480.ms).slideX(begin: -0.08),
            );
          }),
        ],
      ),
    );
  }
}

// ── Today's tasks ────────────────────────────────────────────────────────────

class _TodaySection extends StatelessWidget {
  final List tasks;
  final TaskProvider taskProv;
  final BuildContext context;

  const _TodaySection(
      {required this.tasks,
      required this.taskProv,
      required this.context});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's Tasks",
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white))
              .animate()
              .fadeIn(delay: 520.ms),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            GlassCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const Icon(Icons.wb_sunny_outlined,
                      color: Colors.white24, size: 36),
                  const SizedBox(height: 10),
                  Text('Nothing scheduled for today.',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: Colors.white54),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(
                      'Tap "Add Task" or use the Planner to get started.',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: Colors.white30),
                      textAlign: TextAlign.center),
                ],
              ),
            ).animate().fadeIn(delay: 540.ms)
          else
            ...tasks.map((task) {
              final color = AppTheme.priorityColor(task.priority);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => taskProv.toggleDone(task.id),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: task.done
                              ? color.withOpacity(0.25)
                              : Colors.transparent,
                          border: Border.all(
                              color: task.done ? color : Colors.white24,
                              width: 1.5),
                        ),
                        child: task.done
                            ? Icon(Icons.check_rounded,
                                color: color, size: 14)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: task.done
                                    ? Colors.white38
                                    : Colors.white,
                                decoration: task.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: Colors.white38,
                              ),
                            ),
                            if (task.project.isNotEmpty ||
                                task.startTime.isNotEmpty)
                              const SizedBox(height: 3),
                            Row(
                              children: [
                                if (task.project.isNotEmpty)
                                  Text(task.project,
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: color)),
                                if (task.project.isNotEmpty &&
                                    task.startTime.isNotEmpty)
                                  Text('  ·  ',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: Colors.white24)),
                                if (task.startTime.isNotEmpty)
                                  Text(task.startTime,
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: Colors.white38)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => showTaskForm(context, existing: task),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.edit_rounded,
                              color: Colors.white24, size: 16),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 540.ms).slideY(begin: 0.1),
              );
            }),
        ],
      ),
    );
  }
}
