import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';

class StudentListHeader extends StatelessWidget {
  const StudentListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: DojoHomeColors.gold.withValues(alpha: 0.08),
            border: Border.all(
              color: DojoHomeColors.gold.withValues(alpha: 0.62),
            ),
          ),
          child: const Icon(
            Icons.groups_2_outlined,
            color: DojoHomeColors.gold,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Students',
                style: type.screenTitle.copyWith(color: DojoHomeColors.text),
              ),
              const SizedBox(height: 2),
              Text(
                'Your Dojo Warriors',
                style: type.screenSubtitle.copyWith(color: DojoHomeColors.gold),
              ),
            ],
          ),
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: DojoHomeColors.card,
            border: Border.all(color: DojoHomeColors.cardBorder),
          ),
          child: const Icon(Icons.tune, color: DojoHomeColors.text, size: 19),
        ),
      ],
    );
  }
}

class StudentSearchField extends StatelessWidget {
  const StudentSearchField({super.key});

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return TextField(
      style: type.control.copyWith(color: DojoHomeColors.text),
      decoration: InputDecoration(
        hintText: 'Search students...',
        hintStyle: type.control.copyWith(
          color: DojoHomeColors.muted.withValues(alpha: 0.82),
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: DojoHomeColors.gold,
          size: 19,
        ),
        filled: true,
        fillColor: DojoHomeColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DojoHomeColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DojoHomeColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: DojoHomeColors.gold.withValues(alpha: 0.78),
          ),
        ),
      ),
    );
  }
}

class StudentFilterRow extends StatelessWidget {
  const StudentFilterRow({
    super.key,
    required this.filters,
    required this.selectedIndex,
    this.isBeltRow = false,
  });

  final List<String> filters;
  final int selectedIndex;
  final bool isBeltRow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = selectedIndex == index;
          final label = filters[index];
          final dotColor = isBeltRow ? _beltDotColor(label) : null;
          return _FilterPill(
            label: label,
            selected: selected,
            dotColor: dotColor,
            selectedColor: isBeltRow
                ? DojoHomeColors.grayWash
                : DojoHomeColors.red,
          );
        },
      ),
    );
  }
}

class StudentWarriorCard extends StatelessWidget {
  const StudentWarriorCard({super.key, required this.student});

  final StudentListItem student;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return DojoHomeCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: DojoHomeColors.gold, width: 1.6),
            ),
            child: const Icon(
              Icons.person_outline,
              color: DojoHomeColors.gold,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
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
                const SizedBox(height: 6),
                BeltMiniBadge(
                  label: '${student.belt} Belt',
                  belt: student.belt,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        student.batch,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.cardMeta.copyWith(
                          color: DojoHomeColors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Attendance ${student.attendance}%',
                      style: type.cardMeta.copyWith(
                        color: const Color(0xFFF8EBCD),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Align(
            alignment: Alignment.topRight,
            child: StatusPill(status: student.status),
          ),
        ],
      ),
    );
  }
}

class BeltMiniBadge extends StatelessWidget {
  const BeltMiniBadge({super.key, required this.label, required this.belt});

  final String label;
  final String belt;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    final color = _beltAccent(belt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: type.badge.copyWith(color: color)),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    final color = switch (status) {
      'Paid' => DojoHomeColors.green,
      'Due' => DojoHomeColors.gold,
      'Overdue' => const Color(0xFFFF5F83),
      _ => DojoHomeColors.muted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(status, style: type.badge.copyWith(color: color)),
    );
  }
}

class StudentListItem {
  const StudentListItem({
    required this.name,
    required this.belt,
    required this.batch,
    required this.attendance,
    required this.status,
  });

  final String name;
  final String belt;
  final String batch;
  final int attendance;
  final String status;
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.selectedColor,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? selectedColor : DojoHomeColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected
              ? (selectedColor == DojoHomeColors.red
                    ? const Color(0xFFFF3B45)
                    : DojoHomeColors.muted.withValues(alpha: 0.55))
              : DojoHomeColors.muted.withValues(alpha: 0.52),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              height: 7,
              width: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
          ],
          Text(label, style: type.control.copyWith(color: DojoHomeColors.text)),
        ],
      ),
    );
  }
}

Color _beltAccent(String belt) {
  return switch (belt) {
    'Yellow' => const Color(0xFFFFD12A),
    'Blue' => const Color(0xFF8BC4FF),
    'Brown' => const Color(0xFFFFD65A),
    'Green' => const Color(0xFF39E6B1),
    'Orange' => const Color(0xFFFF872E),
    'White' => DojoHomeColors.text,
    _ => DojoHomeColors.gold,
  };
}

Color _beltDotColor(String label) {
  return switch (label) {
    'White' => const Color(0xFFDCE7F4),
    'Yellow' => const Color(0xFFFFD12A),
    'Orange' => const Color(0xFFFF872E),
    'Blue' => const Color(0xFF8BC4FF),
    'Brown' => const Color(0xFFB17849),
    'Green' => const Color(0xFF39E6B1),
    _ => const Color(0xFFDCE7F4),
  };
}
