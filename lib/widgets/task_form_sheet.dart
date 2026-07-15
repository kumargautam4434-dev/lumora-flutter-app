import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/project_provider.dart';
import '../theme/app_theme.dart';

/// Call this to open the Add / Edit task bottom sheet.
Future<void> showTaskForm(
  BuildContext context, {
  Task? existing,
  DateTime? initialDate,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TaskFormSheet(
      existing: existing,
      initialDate: initialDate ?? DateTime.now(),
    ),
  );
}

class TaskFormSheet extends StatefulWidget {
  final Task? existing;
  final DateTime initialDate;

  const TaskFormSheet({super.key, this.existing, required this.initialDate});

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _notesCtrl;

  late DateTime _selectedDate;
  TimeOfDay? _selectedTime;
  String _selectedProject = '';
  int _priority = 0;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _durationCtrl = TextEditingController(text: t?.duration ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _selectedDate = t?.date ?? widget.initialDate;
    _selectedProject = t?.project ?? '';
    _priority = t?.priority ?? 0;

    if (t != null && t.startTime.isNotEmpty) {
      final parts = t.startTime.split(':');
      if (parts.length == 2) {
        final h = int.tryParse(parts[0]) ?? 0;
        final rest = parts[1].split(' ');
        int m = int.tryParse(rest[0]) ?? 0;
        final isPM = rest.length > 1 && rest[1] == 'PM';
        _selectedTime = TimeOfDay(
          hour: isPM && h != 12 ? h + 12 : (!isPM && h == 12 ? 0 : h),
          minute: m,
        );
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _durationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String get _timeLabel {
    if (_selectedTime == null) return 'Set time';
    final h = _selectedTime!.hourOfPeriod == 0 ? 12 : _selectedTime!.hourOfPeriod;
    final m = _selectedTime!.minute.toString().padLeft(2, '0');
    final period = _selectedTime!.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.violet,
            surface: AppTheme.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.violet,
            surface: AppTheme.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final taskProv = context.read<TaskProvider>();

    final task = Task(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      project: _selectedProject,
      date: _selectedDate,
      startTime: _selectedTime == null ? '' : _timeLabel,
      duration: _durationCtrl.text.trim(),
      priority: _priority,
      done: widget.existing?.done ?? false,
      notes: _notesCtrl.text.trim(),
      createdAt: widget.existing?.createdAt,
    );

    if (widget.existing == null) {
      await taskProv.addTask(task);
    } else {
      await taskProv.updateTask(task);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final projectNames = context.watch<ProjectProvider>().projectNames;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 32 + bottom),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.surface.withOpacity(0.97),
                AppTheme.background.withOpacity(0.99),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withOpacity(0.12), width: 1),
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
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

                  // Title
                  Text(
                    widget.existing == null ? 'New Task' : 'Edit Task',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Task title
                  _label('Title'),
                  _field(
                    controller: _titleCtrl,
                    hint: 'e.g. Edit hero sequence',
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),

                  // Project dropdown
                  _label('Workflow / Project'),
                  _dropdownField(projectNames),
                  const SizedBox(height: 14),

                  // Date + Time row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Date'),
                            _chipButton(
                              label: DateFormat('MMM d, yyyy').format(_selectedDate),
                              icon: Icons.calendar_today_rounded,
                              onTap: _pickDate,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Start Time'),
                            _chipButton(
                              label: _timeLabel,
                              icon: Icons.schedule_rounded,
                              onTap: _pickTime,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Duration
                  _label('Duration (e.g. 2h, 45m)'),
                  _field(
                    controller: _durationCtrl,
                    hint: '1h 30m',
                  ),
                  const SizedBox(height: 14),

                  // Priority
                  _label('Priority'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _priorityChip(0, 'Low'),
                      const SizedBox(width: 8),
                      _priorityChip(1, 'Medium'),
                      const SizedBox(width: 8),
                      _priorityChip(2, 'High'),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Notes
                  _label('Notes (optional)'),
                  _field(
                    controller: _notesCtrl,
                    hint: 'Any details...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: GestureDetector(
                      onTap: _save,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.violetGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.violet.withOpacity(0.45),
                              blurRadius: 18,
                              spreadRadius: -4,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.existing == null ? 'Add Task' : 'Save Changes',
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
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.white54,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  Widget _field({
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            GoogleFonts.poppins(color: Colors.white30, fontSize: 14),
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppTheme.violet.withOpacity(0.7), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: AppTheme.softPink.withOpacity(0.7), width: 1.5),
        ),
      ),
    );
  }

  Widget _dropdownField(List<String> names) {
    // Ensure current value is valid
    if (_selectedProject.isNotEmpty && !names.contains(_selectedProject)) {
      _selectedProject = '';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Colors.white.withOpacity(0.15), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedProject.isEmpty ? null : _selectedProject,
          hint: Text(
            'None',
            style: GoogleFonts.poppins(color: Colors.white30, fontSize: 14),
          ),
          isExpanded: true,
          dropdownColor: AppTheme.surface,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
          items: [
            DropdownMenuItem<String>(
              value: '',
              child: Text('None',
                  style: GoogleFonts.poppins(
                      color: Colors.white54, fontSize: 14)),
            ),
            ...names.map(
              (n) => DropdownMenuItem<String>(value: n, child: Text(n)),
            ),
          ],
          onChanged: (v) => setState(() => _selectedProject = v ?? ''),
        ),
      ),
    );
  }

  Widget _chipButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.accent, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                    color: Colors.white70, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priorityChip(int value, String label) {
    final selected = _priority == value;
    final color = AppTheme.priorityColor(value);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.22) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Colors.white.withOpacity(0.15),
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? color : Colors.white38,
            ),
          ),
        ),
      ),
    );
  }
}
