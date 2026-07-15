import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  int _selectedDay = 2; // Wednesday selected
  bool _showAddTask = false;
  final TextEditingController _taskController = TextEditingController();

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<String> _dates = ['14', '15', '16', '17', '18', '19', '20'];

  final List<_Task> _tasks = [
    _Task(
      title: 'Mechanics & Kinematics',
      subject: 'Physics',
      time: '9:00 AM',
      duration: '2h',
      priority: _Priority.high,
      done: true,
      color: AppTheme.softPink,
    ),
    _Task(
      title: 'Calculus Problem Set',
      subject: 'Mathematics',
      time: '11:30 AM',
      duration: '1.5h',
      priority: _Priority.high,
      done: true,
      color: AppTheme.glow,
    ),
    _Task(
      title: 'Essay: Modernist Literature',
      subject: 'Literature',
      time: '2:00 PM',
      duration: '2h',
      priority: _Priority.medium,
      done: false,
      color: AppTheme.accent,
    ),
    _Task(
      title: 'Periodic Table Review',
      subject: 'Chemistry',
      time: '4:30 PM',
      duration: '1h',
      priority: _Priority.medium,
      done: false,
      color: AppTheme.mint,
    ),
    _Task(
      title: 'Flashcard Session',
      subject: 'All Subjects',
      time: '7:00 PM',
      duration: '45m',
      priority: _Priority.low,
      done: false,
      color: AppTheme.violet,
    ),
  ];

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: _buildWeekSelector()),
                SliverToBoxAdapter(child: _buildSummaryCard()),
                SliverToBoxAdapter(child: _buildTimeline()),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
            Positioned(
              bottom: 24,
              right: 20,
              child: _buildFAB(),
            ),
            if (_showAddTask) _buildAddTaskSheet(),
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
                  'Study Planner',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    foreground: Paint()
                      ..shader = const LinearGradient(
                        colors: [Color(0xFFE0C3FC), Color(0xFF60A5FA)],
                      ).createShader(
                        const Rect.fromLTWH(0, 0, 220, 36),
                      ),
                  ),
                ),
                Text(
                  'July 2026',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            borderRadius: 14,
            child: Row(
              children: [
                const Icon(Icons.filter_list_rounded,
                    color: Colors.white60, size: 18),
                const SizedBox(width: 6),
                Text(
                  'Filter',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: Colors.white60),
                ),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  Widget _buildWeekSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_days.length, (i) {
            final isSelected = i == _selectedDay;
            return GestureDetector(
              onTap: () => setState(() => _selectedDay = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 40,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: isSelected
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: AppTheme.violetGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.violet.withOpacity(0.55),
                            blurRadius: 14,
                            spreadRadius: -2,
                          ),
                        ],
                      )
                    : null,
                child: Column(
                  children: [
                    Text(
                      _days[i],
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: isSelected ? Colors.white : Colors.white38,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _dates[i],
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: isSelected ? Colors.white : Colors.white60,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2),
    );
  }

  Widget _buildSummaryCard() {
    final done = _tasks.where((t) => t.done).length;
    final total = _tasks.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        gradient: LinearGradient(
          colors: [
            AppTheme.violet.withOpacity(0.22),
            AppTheme.indigo.withOpacity(0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderColor: AppTheme.violet.withOpacity(0.35),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today's Progress",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done / $total tasks',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _SummaryBadge(
                    label: '${_tasks.where((t) => t.priority == _Priority.high).length}',
                    color: AppTheme.softPink,
                    icon: Icons.priority_high_rounded),
                const SizedBox(width: 8),
                _SummaryBadge(
                    label: '$done done',
                    color: AppTheme.mint,
                    icon: Icons.check_rounded),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(delay: 280.ms),
    );
  }

  Widget _buildTimeline() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Schedule',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ).animate().fadeIn(delay: 350.ms),
          const SizedBox(height: 14),
          ...List.generate(_tasks.length, (i) {
            return _buildTaskCard(_tasks[i], i);
          }),
        ],
      ),
    );
  }

  Widget _buildTaskCard(_Task task, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline
          Column(
            children: [
              Text(
                task.time,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white38,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.done ? task.color : Colors.transparent,
                  border: Border.all(
                    color: task.color,
                    width: 2,
                  ),
                  boxShadow: task.done
                      ? [
                          BoxShadow(
                            color: task.color.withOpacity(0.6),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              ),
              if (index < _tasks.length - 1)
                Container(
                  width: 1.5,
                  height: 80,
                  color: Colors.white12,
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Card
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _tasks[index] = _Task(
                    title: task.title,
                    subject: task.subject,
                    time: task.time,
                    duration: task.duration,
                    priority: task.priority,
                    done: !task.done,
                    color: task.color,
                  );
                });
              },
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                gradient: LinearGradient(
                  colors: task.done
                      ? [
                          task.color.withOpacity(0.12),
                          task.color.withOpacity(0.06),
                        ]
                      : [
                          Colors.white.withOpacity(0.09),
                          Colors.white.withOpacity(0.04),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderColor: task.done
                    ? task.color.withOpacity(0.4)
                    : Colors.white.withOpacity(0.15),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _PriorityDot(priority: task.priority),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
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
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.book_outlined,
                                  color: task.color, size: 13),
                              const SizedBox(width: 4),
                              Text(
                                task.subject,
                                style: GoogleFonts.poppins(
                                    fontSize: 11, color: task.color),
                              ),
                              const SizedBox(width: 12),
                              Icon(Icons.schedule_rounded,
                                  color: Colors.white38, size: 13),
                              const SizedBox(width: 4),
                              Text(
                                task.duration,
                                style: GoogleFonts.poppins(
                                    fontSize: 11, color: Colors.white38),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: task.done
                            ? task.color.withOpacity(0.25)
                            : Colors.white.withOpacity(0.08),
                        border: Border.all(
                          color: task.done
                              ? task.color.withOpacity(0.6)
                              : Colors.white24,
                          width: 1.5,
                        ),
                        boxShadow: task.done
                            ? [
                                BoxShadow(
                                  color: task.color.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: -2,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        task.done ? Icons.check_rounded : Icons.circle_outlined,
                        color: task.done ? task.color : Colors.white30,
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 400 + index * 90)).slideX(begin: 0.1),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => setState(() => _showAddTask = true),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.violetGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.violet.withOpacity(0.6),
              blurRadius: 20,
              spreadRadius: -2,
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    ).animate().scale(delay: 600.ms, duration: 400.ms).fadeIn(delay: 600.ms);
  }

  Widget _buildAddTaskSheet() {
    return GestureDetector(
      onTap: () => setState(() => _showAddTask = false),
      child: Container(
        color: Colors.black54,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {},
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.surface.withOpacity(0.95),
                        AppTheme.background.withOpacity(0.98),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28)),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Add New Task',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: TextField(
                            controller: _taskController,
                            style: GoogleFonts.poppins(
                                color: Colors.white, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Task title...',
                              hintStyle: GoogleFonts.poppins(
                                  color: Colors.white38, fontSize: 14),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.08),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                    color: Colors.white.withOpacity(0.2)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                    color: Colors.white.withOpacity(0.15)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                    color: AppTheme.violet.withOpacity(0.6),
                                    width: 1.5),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: GestureDetector(
                          onTap: () {
                            final text = _taskController.text.trim();
                            if (text.isNotEmpty) {
                              setState(() {
                                _tasks.add(_Task(
                                  title: text,
                                  subject: 'General',
                                  time: '8:00 PM',
                                  duration: '1h',
                                  priority: _Priority.low,
                                  done: false,
                                  color: AppTheme.glow,
                                ));
                                _taskController.clear();
                                _showAddTask = false;
                              });
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppTheme.violetGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.violet.withOpacity(0.5),
                                  blurRadius: 16,
                                  spreadRadius: -4,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Add Task',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().slideY(begin: 0.3, duration: 300.ms).fadeIn(),
          ),
        ),
      ),
    );
  }
}

class _Task {
  final String title;
  final String subject;
  final String time;
  final String duration;
  final _Priority priority;
  final bool done;
  final Color color;

  const _Task({
    required this.title,
    required this.subject,
    required this.time,
    required this.duration,
    required this.priority,
    required this.done,
    required this.color,
  });
}

enum _Priority { high, medium, low }

class _PriorityDot extends StatelessWidget {
  final _Priority priority;

  const _PriorityDot({required this.priority});

  Color get color {
    switch (priority) {
      case _Priority.high:
        return AppTheme.softPink;
      case _Priority.medium:
        return AppTheme.accent;
      case _Priority.low:
        return AppTheme.mint;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.7),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _SummaryBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.15),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
