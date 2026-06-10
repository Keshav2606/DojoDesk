import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../../students/widgets/students_list_widgets.dart';
import '../../training/models/training_models.dart';

enum RollCallStatus { present, absent, late, excused }

class RollCallStudent {
  const RollCallStudent({
    required this.id,
    required this.name,
    required this.belt,
    required this.avatarColor,
    required this.status,
  });

  final String id;
  final String name;
  final String belt;
  final Color avatarColor;
  final RollCallStatus status;
}

class AttendanceHeader extends StatelessWidget {
  const AttendanceHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Row(
      children: [
        InkWell(
          onTap: onBack,
          customBorder: const CircleBorder(),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: DojoHomeColors.card,
              border: Border.all(color: DojoHomeColors.cardBorder),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: DojoHomeColors.text,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.screenTitle.copyWith(
                  color: DojoHomeColors.text,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.screenSubtitle.copyWith(color: DojoHomeColors.gold),
              ),
            ],
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class BatchSelectionCard extends StatelessWidget {
  const BatchSelectionCard({
    super.key,
    required this.batch,
    required this.selected,
    required this.onTap,
  });

  final TrainingBatch batch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: DojoHomeCard(
        borderColor: selected
            ? DojoHomeColors.gold.withValues(alpha: 0.8)
            : DojoHomeColors.cardBorder,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            GlowIcon(
              icon: Icons.groups_2_outlined,
              color: selected ? DojoHomeColors.gold : DojoHomeColors.muted,
              background: selected
                  ? DojoHomeColors.goldWash
                  : DojoHomeColors.grayWash,
              size: 36,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    batch.name,
                    style: type.cardTitle.copyWith(color: DojoHomeColors.text),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${batch.timeLabel} • ${batch.daysLabel}',
                    style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${batch.studentCount}',
              style: type.cardTitle.copyWith(color: DojoHomeColors.gold),
            ),
          ],
        ),
      ),
    );
  }
}

class DateSummaryCard extends StatelessWidget {
  const DateSummaryCard({
    super.key,
    required this.date,
    required this.onTap,
    this.isLoading = false,
  });

  final DateTime date;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: DojoHomeCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance Date',
                    style: type.cardMeta.copyWith(
                      color: DojoHomeColors.text.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _formatAttendanceDate(date),
                    style: type.screenTitle.copyWith(
                      color: DojoHomeColors.text,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
            isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const GlowIcon(
                    icon: Icons.calendar_month_outlined,
                    color: DojoHomeColors.gold,
                    background: DojoHomeColors.goldWash,
                    size: 40,
                  ),
          ],
        ),
      ),
    );
  }
}

class AttendanceScheduleHint extends StatelessWidget {
  const AttendanceScheduleHint({super.key, required this.daysLabel});

  final String daysLabel;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return DojoHomeCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const Icon(
            Icons.event_available_outlined,
            color: DojoHomeColors.gold,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Scheduled days: $daysLabel',
              style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatAttendanceDate(DateTime date) {
  const weekdays = <int, String>{
    DateTime.monday: 'Monday',
    DateTime.tuesday: 'Tuesday',
    DateTime.wednesday: 'Wednesday',
    DateTime.thursday: 'Thursday',
    DateTime.friday: 'Friday',
    DateTime.saturday: 'Saturday',
    DateTime.sunday: 'Sunday',
  };
  const months = <int, String>{
    DateTime.january: 'January',
    DateTime.february: 'February',
    DateTime.march: 'March',
    DateTime.april: 'April',
    DateTime.may: 'May',
    DateTime.june: 'June',
    DateTime.july: 'July',
    DateTime.august: 'August',
    DateTime.september: 'September',
    DateTime.october: 'October',
    DateTime.november: 'November',
    DateTime.december: 'December',
  };

  return '${weekdays[date.weekday]}, ${date.day.toString().padLeft(2, '0')} ${months[date.month]} ${date.year}';
}

class AttendanceSummaryCard extends StatelessWidget {
  const AttendanceSummaryCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Expanded(
      child: DojoHomeCard(
        padding: const EdgeInsets.all(11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GlowIcon(
                  icon: icon,
                  color: color,
                  background: color.withValues(alpha: 0.17),
                  size: 32,
                ),
                const Spacer(),
                Text(
                  '$value',
                  style: type.screenTitle.copyWith(color: color, fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 11),
            Text(
              label,
              style: type.cardMeta.copyWith(
                color: DojoHomeColors.text.withValues(alpha: 0.58),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RollCallStudentCard extends StatelessWidget {
  const RollCallStudentCard({
    super.key,
    required this.student,
    required this.onStatusChanged,
    this.readOnly = false,
  });

  final RollCallStudent student;
  final ValueChanged<RollCallStatus> onStatusChanged;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return DojoHomeCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: student.avatarColor,
            child: Icon(
              Icons.person,
              color: Colors.white.withValues(alpha: 0.92),
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.cardTitle.copyWith(color: DojoHomeColors.text),
                ),
                const SizedBox(height: 5),
                BeltMiniBadge(
                  label: '${student.belt} Belt',
                  belt: student.belt,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusButtons(
            selected: student.status,
            onChanged: onStatusChanged,
            enabled: !readOnly,
          ),
        ],
      ),
    );
  }
}

class _StatusButtons extends StatelessWidget {
  const _StatusButtons({
    required this.selected,
    required this.onChanged,
    required this.enabled,
  });

  final RollCallStatus selected;
  final ValueChanged<RollCallStatus> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusButton(
          label: 'P',
          status: RollCallStatus.present,
          selected: selected == RollCallStatus.present,
          color: DojoHomeColors.green,
          onTap: onChanged,
          enabled: enabled,
        ),
        const SizedBox(width: 5),
        _StatusButton(
          label: 'A',
          status: RollCallStatus.absent,
          selected: selected == RollCallStatus.absent,
          color: const Color(0xFFFF4A55),
          onTap: onChanged,
          enabled: enabled,
        ),
        const SizedBox(width: 5),
        _StatusButton(
          label: 'L',
          status: RollCallStatus.late,
          selected: selected == RollCallStatus.late,
          color: const Color(0xFFFFB300),
          onTap: onChanged,
          enabled: enabled,
        ),
        const SizedBox(width: 5),
        _StatusButton(
          label: 'E',
          status: RollCallStatus.excused,
          selected: selected == RollCallStatus.excused,
          color: DojoHomeColors.text.withValues(alpha: 0.66),
          selectedColor: const Color(0xFF4A4A4A),
          onTap: onChanged,
          enabled: enabled,
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.status,
    required this.selected,
    required this.color,
    required this.onTap,
    required this.enabled,
    this.selectedColor,
  });

  final String label;
  final RollCallStatus status;
  final bool selected;
  final Color color;
  final Color? selectedColor;
  final ValueChanged<RollCallStatus> onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    final fill = selected ? (selectedColor ?? color) : Colors.transparent;
    return InkWell(
      onTap: enabled ? () => onTap(status) : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? fill
                : color.withValues(alpha: enabled ? 0.58 : 0.25),
          ),
        ),
        child: Text(
          label,
          style: type.cardTitle.copyWith(
            color: enabled
                ? (selected ? DojoHomeColors.text : color)
                : DojoHomeColors.muted.withValues(alpha: 0.6),
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}
