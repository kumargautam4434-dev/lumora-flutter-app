import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/task_form_sheet.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  // Start the week on the current date
  late DateTime _focusDate;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusDate = now;
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  /// 7-day window centred on _focusDate
  List<DateTime> get _week {
    final start = _focusDate.subtract(const Duration(days: 3));
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: SafeArea(
        child: Consumer2<TaskProvider, ProjectProvider>(
          builder: (context, taskProv, projProv, _) {
            final tasks = taskProv.tasksForDate(_selectedDate);
            final done = tasks.where((t) => t.done).length;

            return Stack(
              children: [
                CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _buildHeader()),
                    SliverToBoxAdapter(child: _buildWeekPicker()),
                    SliverToBoxAdapter(
                      child: _buildSummaryRow(tasks.length, done),
                    ),
                    SliverToBoxAdapter(
                      child: _buildTaskList(context, tasks, taskProv),
                    ),
                    const SliverToBoxAdapter(
                        child: SizedBox(height: 110)),
                  ],
                ),
                Positioned(
                  bottom: 24,
                  right: 20,
                  child: _buildFAB(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [Color(0xFFE0C3FC), Color(0xFF60A5FA)],
                  ).createShader(b),
                  child: Text(
                    'Planner',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(_selectedDate),
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: Colors.white38),
                ),
              ],
            ),
          ),
          // Navigate weeks
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            borderRadius: 14,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _focusDate =
                      _focusDate.subtract(const Duration(days: 7))),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.chevron_left_rounded,
                        color: Colors.white54, size: 20),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _focusDate =
                      _focusDate.add(const Duration(days: 7))),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.chevron_right_rounded,
                        color: Colors.white54, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  // ── Week picker ────────────────────────────────────────────────────────────

  Widget _buildWeekPicker() {
    final days = _week;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: days.map((d) {
            final selected = _isSameDay(d, _selectedDate);
            final today = _isToday(d);
            return GestureDetector(
              onTap: () => setState(() => _selectedDate = d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: selected
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: AppTheme.violetGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.violet.withOpacity(0.5),
                            blurRadius: 12,
                            spreadRadius: -2,
                          )
                        ],
                      )
                    : null,
                child: Column(
                  children: [
                    Text(
                      DateFormat('EEE').format(d).substring(0, 3),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: selected
                            ? Colors.white
                            : today
                                ? AppTheme.accent
                                : Colors.white38,
                        fontWeight: selected || today
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('d').format(d),
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        color: selected
                            ? Colors.white
                            : today
                                ? AppTheme.accent
                                : Colors.white60,
                        fontWeight: selected || today
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ).animate().fadeIn(delay: 140.ms).slideY(begin: 0.2),
    );
  }

  // ── Summary row ────────────────────────────────────────────────────────────

  Widget _buildSummaryRow(int total, int done) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: GlassCard(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        gradient: LinearGradient(
          colors: [
            AppTheme.violet.withOpacity(0.18),
            AppTheme.indigo.withOpacity(0.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderColor: AppTheme.violet.withOpacity(0.30),
        child: Row(
          children: [
            Expanded(
              child: total == 0
                  ? Text('No tasks — tap + to add one',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: Colors.white38))
                  : Text(
                      '$done of $total tasks completed',
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white),
                    ),
            ),
            if (total > 0)
              _Chip(
                  label: '$done done',
                  color: AppTheme.mint,
                  icon: Icons.check_rounded),
          ],
        ),
      ).animate().fadeIn(delay: 240.ms),
    );
  }

  // ── Task list ──────────────────────────────────────────────────────────────

  Widget _buildTaskList(
      BuildContext context, List<Task> tasks, TaskProvider prov) {
    if (tasks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Icon(Icons.event_available_rounded,
                  color: Colors.white24, size: 40),
              const SizedBox(height: 12),
              Text(
                'No tasks for this day.',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: Colors.white54),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the + button to schedule something.',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: Colors.white30),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 300.ms),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Schedule',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white))
              .animate()
              .fadeIn(delay: 290.ms),
          const SizedBox(height: 12),
          ...tasks.asMap().entries.map((entry) {
            final i = entry.key;
            final task = entry.value;
            return _buildTaskCard(context, task, i, prov);
          }),
        ],
      ),
    );
  }

  Widget _buildTaskCard(
      BuildContext context, Task task, int i, TaskProvider prov) {
    final color = AppTheme.priorityColor(task.priority);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Text(
                  task.startTime.isEmpty ? '—' : task.startTime,
                  style: GoogleFonts.poppins(
                      fontSize: 9, color: Colors.white30),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        task.done ? color : Colors.transparent,
                    border: Border.all(color: color, width: 2),
                    boxShadow: task.done
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.6),
                              blurRadius: 6,
                              spreadRadius: 1,
                            )
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Card
          Expanded(
            child: Dismissible(
              key: ValueKey(task.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppTheme.softPink.withOpacity(0.2),
                ),
                child: const Icon(Icons.delete_rounded,
                    color: AppTheme.softPink),
              ),
              confirmDismiss: (_) => _confirmDelete(context),
              onDismissed: (_) => prov.deleteTask(task.id),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                gradient: LinearGradient(
                  colors: task.done
                      ? [
                          color.withOpacity(0.12),
                          color.withOpacity(0.05),
                        ]
                      : [
                          Colors.white.withOpacity(0.08),
                          Colors.white.withOpacity(0.03),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderColor: task.done
                    ? color.withOpacity(0.35)
                    : Colors.white.withOpacity(0.13),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                  boxShadow: [
                                    BoxShadow(
                                      color: color.withOpacity(0.7),
                                      blurRadius: 5,
                                      spreadRadius: 1,
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: task.done
                                        ? Colors.white38
                                        : Colors.white,
                                    decoration: task.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: Colors.white38,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              if (task.project.isNotEmpty) ...[
                                Icon(Icons.work_outline_rounded,
                                    color: color, size: 12),
                                const SizedBox(width: 4),
                                Text(task.project,
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, color: color)),
                                const SizedBox(width: 10),
                              ],
                              if (task.duration.isNotEmpty) ...[
                                Icon(Icons.timer_outlined,
                                    color: Colors.white30,
                                    size: 12),
                                const SizedBox(width: 4),
                                Text(task.duration,
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: Colors.white30)),
                              ],
                            ],
                          ),
                          if (task.notes.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(task.notes,
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.white30,
                                    fontStyle: FontStyle.italic),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        // Edit
                        GestureDetector(
                          onTap: () => showTaskForm(context, existing: task),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.edit_rounded,
                                color: Colors.white24, size: 16),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Toggle done
                        GestureDetector(
                          onTap: () => prov.toggleDone(task.id),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: task.done
                                  ? color.withOpacity(0.22)
                                  : Colors.transparent,
                              border: Border.all(
                                  color: task.done
                                      ? color
                                      : Colors.white24,
                                  width: 1.5),
                            ),
                            child: task.done
                                ? Icon(Icons.check_rounded,
                                    color: color, size: 14)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(delay: Duration(milliseconds: 300 + i * 60)),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete task?',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.w600)),
        content: Text('This cannot be undone.',
            style: GoogleFonts.poppins(color: Colors.white54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete',
                style: GoogleFonts.poppins(color: AppTheme.softPink)),
          ),
        ],
      ),
    );
  }

  // ── FAB ────────────────────────────────────────────────────────────────────

  Widget _buildFAB(BuildContext context) {
    return GestureDetector(
      onTap: () => showTaskForm(context, initialDate: _selectedDate),
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.violetGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.violet.withOpacity(0.60),
              blurRadius: 22,
              spreadRadius: -2,
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
    ).animate().scale(delay: 500.ms, duration: 380.ms).fadeIn(delay: 500.ms);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _Chip(
      {required this.label, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.14),
        border: Border.all(color: color.withOpacity(0.38), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
