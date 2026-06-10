import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../widgets/attendance_widgets.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  AttendanceBatch? _selectedBatch;
  late final List<RollCallStudent> _students = List.of(_initialStudents);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _selectedBatch == null
                ? _BatchSelectionView(
                    selectedBatch: _selectedBatch,
                    onSelectBatch: (batch) {
                      setState(() => _selectedBatch = batch);
                    },
                  )
                : _RollCallView(
                    batch: _selectedBatch!,
                    students: _students,
                    onBack: () => setState(() => _selectedBatch = null),
                    onStatusChanged: _setStudentStatus,
                  ),
          ),
        ),
      ),
    );
  }

  void _setStudentStatus(RollCallStudent student, RollCallStatus status) {
    setState(() {
      final index = _students.indexOf(student);
      _students[index] = RollCallStudent(
        name: student.name,
        belt: student.belt,
        avatarColor: student.avatarColor,
        status: status,
      );
    });
  }
}

class _BatchSelectionView extends StatelessWidget {
  const _BatchSelectionView({
    required this.selectedBatch,
    required this.onSelectBatch,
  });

  final AttendanceBatch? selectedBatch;
  final ValueChanged<AttendanceBatch> onSelectBatch;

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
              for (final batch in _batches) ...[
                BatchSelectionCard(
                  batch: batch,
                  selected: selectedBatch?.name == batch.name,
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
    required this.students,
    required this.onBack,
    required this.onStatusChanged,
  });

  final AttendanceBatch batch;
  final List<RollCallStudent> students;
  final VoidCallback onBack;
  final void Function(RollCallStudent student, RollCallStatus status)
  onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final counts = _AttendanceCounts.fromStudents(students);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
          sliver: SliverList.list(
            children: [
              AttendanceHeader(
                title: 'Mark Attendance',
                subtitle: '${batch.name} — Today',
                onBack: onBack,
              ),
              const SizedBox(height: 16),
              const DateSummaryCard(),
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
              for (final student in students) ...[
                RollCallStudentCard(
                  student: student,
                  onStatusChanged: (status) => onStatusChanged(student, status),
                ),
                const SizedBox(height: 9),
              ],
              const SizedBox(height: 6),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {},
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
                  child: const Text('Save Attendance'),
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

const _batches = <AttendanceBatch>[
  AttendanceBatch(
    name: 'Morning Dojo Batch',
    time: '6:00 AM',
    students: 18,
    focus: 'Kihon',
  ),
  AttendanceBatch(
    name: 'Evening Kumite Batch',
    time: '5:30 PM',
    students: 17,
    focus: 'Kumite',
  ),
  AttendanceBatch(
    name: 'Beginner Kyu Batch',
    time: '7:00 PM',
    students: 12,
    focus: 'Basics',
  ),
];

const _initialStudents = <RollCallStudent>[
  RollCallStudent(
    name: 'Arjun Mehta',
    belt: 'Blue',
    avatarColor: Color(0xFF8DA3B8),
    status: RollCallStatus.present,
  ),
  RollCallStudent(
    name: 'Nisha Rao',
    belt: 'Green',
    avatarColor: Color(0xFFC23C5D),
    status: RollCallStatus.absent,
  ),
  RollCallStudent(
    name: 'Kabir Singh',
    belt: 'Yellow',
    avatarColor: Color(0xFF4B302A),
    status: RollCallStatus.late,
  ),
  RollCallStudent(
    name: 'Riya Sharma',
    belt: 'Orange',
    avatarColor: Color(0xFF1B1715),
    status: RollCallStatus.excused,
  ),
  RollCallStudent(
    name: 'Ayaan Khan',
    belt: 'White',
    avatarColor: Color(0xFF45627B),
    status: RollCallStatus.present,
  ),
];
