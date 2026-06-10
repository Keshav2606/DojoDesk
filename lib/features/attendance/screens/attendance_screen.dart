import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../../training/controllers/dojo_training_controller.dart';
import '../../training/models/training_models.dart';
import '../widgets/attendance_widgets.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  TrainingBatch? _selectedBatch;
  DateTime _selectedDate = DateTime.now();
  final _statusByStudentId = <String, RollCallStatus>{};
  bool _isSavingAttendance = false;
  bool _isLoadingAttendance = false;
  bool _hasSavedAttendanceForDate = false;

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(dojoTrainingControllerProvider);

    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(dojoTrainingControllerProvider.notifier).reload(),
              child: trainingState.when(
                loading: () => const _AttendanceStateView(
                  icon: Icons.hourglass_top_rounded,
                  message: 'Loading batches...',
                ),
                error: (error, _) => _AttendanceStateView(
                  icon: Icons.error_outline,
                  message: error.toString(),
                ),
                data: (data) {
                  final selectedBatch = _activeSelectedBatch(data.batches);

                  if (selectedBatch == null) {
                    return _BatchSelectionView(
                      batches: data.batches,
                      selectedBatch: selectedBatch,
                      onSelectBatch: _selectBatch,
                    );
                  }

                  return _RollCallView(
                    batch: selectedBatch,
                    selectedDate: _selectedDate,
                    students: _rollCallStudents(data.students, selectedBatch),
                    onBack: () => setState(() => _selectedBatch = null),
                    onStatusChanged: _setStudentStatus,
                    onPickDate: () => _pickAttendanceDate(selectedBatch),
                    onSave: _saveAttendance,
                    isSaving: _isSavingAttendance,
                    isLoadingAttendance: _isLoadingAttendance,
                    isReadOnly: _isBackDatedAttendance,
                    hasSavedAttendance: _hasSavedAttendanceForDate,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setStudentStatus(RollCallStudent student, RollCallStatus status) {
    setState(() {
      _statusByStudentId[student.id] = status;
    });
  }

  Future<void> _selectBatch(TrainingBatch batch) async {
    final selectedDate = _defaultAttendanceDate(batch);
    setState(() {
      _selectedBatch = batch;
      _selectedDate = selectedDate;
      _statusByStudentId.clear();
      _hasSavedAttendanceForDate = false;
    });
    await _loadAttendanceFor(batch, selectedDate);
  }

  Future<void> _pickAttendanceDate(TrainingBatch batch) async {
    final today = _dateOnly(DateTime.now());
    if (batch.days.isEmpty) {
      _showAttendanceMessage('Add scheduled days to this batch first.');
      return;
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dateOnly(_selectedDate),
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: today,
      selectableDayPredicate: (date) => _isScheduledBatchDate(batch, date),
    );

    if (pickedDate == null || _isSameDate(pickedDate, _selectedDate)) return;

    setState(() {
      _selectedDate = _dateOnly(pickedDate);
      _statusByStudentId.clear();
      _hasSavedAttendanceForDate = false;
    });
    await _loadAttendanceFor(batch, pickedDate);
  }

  Future<void> _loadAttendanceFor(TrainingBatch batch, DateTime date) async {
    if (!mounted) return;

    setState(() => _isLoadingAttendance = true);
    try {
      final marks = await ref
          .read(dojoTrainingControllerProvider.notifier)
          .loadAttendanceMarks(batchId: batch.id, sessionDate: date);

      if (!mounted) return;

      setState(() {
        _statusByStudentId
          ..clear()
          ..addAll({
            for (final mark in marks.entries)
              mark.key: _attendanceStatusFromValue(mark.value),
          });
        _hasSavedAttendanceForDate = marks.isNotEmpty;
      });
    } catch (_) {
      if (!mounted) return;
      _showAttendanceMessage('Unable to load attendance for this date.');
    } finally {
      if (mounted) {
        setState(() => _isLoadingAttendance = false);
      }
    }
  }

  Future<void> _saveAttendance(
    TrainingBatch batch,
    List<RollCallStudent> students,
  ) async {
    if (_isSavingAttendance || students.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSavingAttendance = true);

    final success = await ref
        .read(dojoTrainingControllerProvider.notifier)
        .saveAttendance(
          SaveAttendanceInput(
            batchId: batch.id,
            sessionDate: _selectedDate,
            marks: [
              for (final student in students)
                AttendanceStudentMark(
                  studentId: student.id,
                  status: _attendanceStatusValue(student.status),
                ),
            ],
          ),
        );

    if (!mounted) return;

    setState(() => _isSavingAttendance = false);
    if (success) {
      setState(() => _hasSavedAttendanceForDate = true);
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Attendance saved for ${batch.name}.'
              : 'Unable to save attendance. Please try again.',
        ),
      ),
    );
  }

  TrainingBatch? _activeSelectedBatch(List<TrainingBatch> batches) {
    final selectedBatchId = _selectedBatch?.id;
    if (selectedBatchId == null) return null;
    return batches.where((batch) => batch.id == selectedBatchId).firstOrNull;
  }

  List<RollCallStudent> _rollCallStudents(
    List<TrainingStudent> students,
    TrainingBatch batch,
  ) {
    return students
        .where((student) => student.batchId == batch.id)
        .map(
          (student) => RollCallStudent(
            id: student.id,
            name: student.fullName,
            belt: displayBelt(student.currentBelt),
            avatarColor: _avatarColorFor(student.id),
            status: _statusByStudentId[student.id] ?? RollCallStatus.present,
          ),
        )
        .toList();
  }

  Color _avatarColorFor(String seed) {
    const colors = <Color>[
      Color(0xFF8DA3B8),
      Color(0xFFC23C5D),
      Color(0xFF4B302A),
      Color(0xFF45627B),
      Color(0xFF5F6F52),
      Color(0xFF725A7A),
    ];
    return colors[seed.hashCode.abs() % colors.length];
  }

  DateTime _defaultAttendanceDate(TrainingBatch batch) {
    final today = _dateOnly(DateTime.now());
    for (var offset = 0; offset <= 365; offset += 1) {
      final date = today.subtract(Duration(days: offset));
      if (_isScheduledBatchDate(batch, date)) return date;
    }
    return today;
  }

  bool _isScheduledBatchDate(TrainingBatch batch, DateTime date) {
    if (batch.days.isEmpty) return false;
    return batch.days.contains(_batchDayIndex(date));
  }

  int _batchDayIndex(DateTime date) {
    return date.weekday == DateTime.sunday ? 0 : date.weekday;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _isSameDate(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  bool get _isBackDatedAttendance {
    return !_isSameDate(_selectedDate, DateTime.now());
  }

  String _attendanceStatusValue(RollCallStatus status) {
    return switch (status) {
      RollCallStatus.present => 'present',
      RollCallStatus.absent => 'absent',
      RollCallStatus.late => 'late',
      RollCallStatus.excused => 'excused',
    };
  }

  RollCallStatus _attendanceStatusFromValue(String status) {
    return switch (status) {
      'present' => RollCallStatus.present,
      'absent' => RollCallStatus.absent,
      'late' => RollCallStatus.late,
      'excused' => RollCallStatus.excused,
      _ => RollCallStatus.present,
    };
  }

  void _showAttendanceMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _BatchSelectionView extends StatelessWidget {
  const _BatchSelectionView({
    required this.batches,
    required this.selectedBatch,
    required this.onSelectBatch,
  });

  final List<TrainingBatch> batches;
  final TrainingBatch? selectedBatch;
  final ValueChanged<TrainingBatch> onSelectBatch;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 78),
          sliver: SliverList.list(
            children: [
              Text(
                'Select Training Batch',
                style: type.screenTitle.copyWith(color: DojoHomeColors.text),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose a batch before starting dojo roll call.',
                style: type.screenSubtitle.copyWith(color: DojoHomeColors.gold),
              ),
              const SizedBox(height: 14),
              if (batches.isEmpty)
                const _AttendanceStateCard(
                  icon: Icons.groups_2_outlined,
                  message: 'No batches found. Create a batch before roll call.',
                )
              else
                for (final batch in batches) ...[
                  BatchSelectionCard(
                    batch: batch,
                    selected: selectedBatch?.id == batch.id,
                    onTap: () => onSelectBatch(batch),
                  ),
                  const SizedBox(height: 9),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RollCallView extends StatelessWidget {
  const _RollCallView({
    required this.batch,
    required this.selectedDate,
    required this.students,
    required this.onBack,
    required this.onStatusChanged,
    required this.onPickDate,
    required this.onSave,
    required this.isSaving,
    required this.isLoadingAttendance,
    required this.isReadOnly,
    required this.hasSavedAttendance,
  });

  final TrainingBatch batch;
  final DateTime selectedDate;
  final List<RollCallStudent> students;
  final VoidCallback onBack;
  final void Function(RollCallStudent student, RollCallStatus status)
  onStatusChanged;
  final VoidCallback onPickDate;
  final void Function(TrainingBatch batch, List<RollCallStudent> students)
  onSave;
  final bool isSaving;
  final bool isLoadingAttendance;
  final bool isReadOnly;
  final bool hasSavedAttendance;

  @override
  Widget build(BuildContext context) {
    final hasNoSavedPastAttendance = isReadOnly && !hasSavedAttendance;
    final counts = _AttendanceCounts.fromStudents(
      hasNoSavedPastAttendance ? const [] : students,
    );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
          sliver: SliverList.list(
            children: [
              AttendanceHeader(
                title: isReadOnly ? 'View Attendance' : 'Mark Attendance',
                subtitle: batch.name,
                onBack: onBack,
              ),
              const SizedBox(height: 16),
              DateSummaryCard(
                date: selectedDate,
                onTap: onPickDate,
                isLoading: isLoadingAttendance,
              ),
              const SizedBox(height: 10),
              AttendanceScheduleHint(daysLabel: batch.daysLabel),
              const SizedBox(height: 14),
              Row(
                children: [
                  AttendanceSummaryCard(
                    icon: Icons.how_to_reg_outlined,
                    value: counts.present,
                    label: 'Present',
                    color: DojoHomeColors.green,
                  ),
                  const SizedBox(width: 9),
                  AttendanceSummaryCard(
                    icon: Icons.person_remove_outlined,
                    value: counts.absent,
                    label: 'Absent',
                    color: const Color(0xFFFF5F68),
                  ),
                  const SizedBox(width: 9),
                  AttendanceSummaryCard(
                    icon: Icons.schedule_outlined,
                    value: counts.late,
                    label: 'Late',
                    color: const Color(0xFFFFC400),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const DojoHomeSectionHeader(
                title: 'Dojo Roll Call',
                showAccent: true,
              ),
              const SizedBox(height: 10),
              if (isLoadingAttendance)
                const _AttendanceStateCard(
                  icon: Icons.hourglass_top_rounded,
                  message: 'Loading attendance for selected date...',
                )
              else if (students.isEmpty)
                const _AttendanceStateCard(
                  icon: Icons.person_search_outlined,
                  message: 'No active students are linked to this batch.',
                )
              else if (hasNoSavedPastAttendance)
                const _AttendanceStateCard(
                  icon: Icons.event_busy_outlined,
                  message: 'No attendance was saved for this date.',
                )
              else
                for (final student in students) ...[
                  RollCallStudentCard(
                    student: student,
                    readOnly: isReadOnly,
                    onStatusChanged: (status) =>
                        onStatusChanged(student, status),
                  ),
                  const SizedBox(height: 9),
                ],
              const SizedBox(height: 6),
              if (isReadOnly)
                const _AttendanceStateCard(
                  icon: Icons.lock_outline,
                  message: 'Back dated attendance is view only.',
                )
              else
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                        students.isEmpty || isSaving || isLoadingAttendance
                        ? null
                        : () => onSave(batch, students),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB40000),
                      foregroundColor: DojoHomeColors.text,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: Theme.of(context)
                          .extension<DojoTypography>()!
                          .screenSubtitle
                          .copyWith(fontSize: 14.5),
                    ),
                    child: Text(isSaving ? 'Saving...' : 'Save Attendance'),
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}

class _AttendanceStateView extends StatelessWidget {
  const _AttendanceStateView({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 78),
          sliver: SliverToBoxAdapter(
            child: _AttendanceStateCard(icon: icon, message: message),
          ),
        ),
      ],
    );
  }
}

class _AttendanceStateCard extends StatelessWidget {
  const _AttendanceStateCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return DojoHomeCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: DojoHomeColors.gold, size: 28),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: DojoHomeColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCounts {
  const _AttendanceCounts({
    required this.present,
    required this.absent,
    required this.late,
  });

  final int present;
  final int absent;
  final int late;

  factory _AttendanceCounts.fromStudents(List<RollCallStudent> students) {
    return _AttendanceCounts(
      present: students
          .where((student) => student.status == RollCallStatus.present)
          .length,
      absent: students
          .where((student) => student.status == RollCallStatus.absent)
          .length,
      late: students
          .where((student) => student.status == RollCallStatus.late)
          .length,
    );
  }
}
