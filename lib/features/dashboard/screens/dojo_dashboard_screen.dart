import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_state.dart';
import '../../academy/controllers/current_academy_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../training/controllers/dojo_training_controller.dart';
import '../../training/models/training_models.dart';
import '../widgets/dojo_home_widgets.dart';

class DojoDashboardScreen extends StatelessWidget {
  const DojoDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
                  sliver: SliverList.list(
                    children: [
                      const _HomeHeader(),
                      const SizedBox(height: 18),
                      const _StatScroller(),
                      const SizedBox(height: 22),
                      DojoHomeSectionHeader(
                        title: 'Quick Actions',
                        showAccent: true,
                      ),
                      const SizedBox(height: 12),
                      const _QuickActionsGrid(),
                      const SizedBox(height: 20),
                      const _TodayScheduleSection(),
                      const SizedBox(height: 18),
                      const _DueFeesAlert(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final academyState = ref.watch(currentAcademyControllerProvider);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'Oss, Sensei',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: DojoHomeColors.text,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0,
                          ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.sports_martial_arts,
                    color: DojoHomeColors.text,
                    size: 19,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              academyState.when(
                data: (academy) => Text(
                  academy?.name ?? 'Your Dojo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                loading: () => Text(
                  'Loading dojo...',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.muted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                error: (_, _) => Text(
                  'Academy unavailable',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _ProfileSettingsButton(),
            const SizedBox(width: 8),
            _LogoutButton(
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                ref.read(selectedNavIndexProvider.notifier).setIndex(0);
                ref.read(selectedMoreIndexProvider.notifier).setIndex(0);
                ref.read(appStageProvider.notifier).setStage(AppStage.login);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileSettingsButton extends ConsumerWidget {
  const _ProfileSettingsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Tooltip(
      message: 'Profile and settings',
      child: SizedBox(
        width: 44,
        height: 44,
        child: IconButton(
          onPressed: () {
            ref.read(selectedMoreIndexProvider.notifier).setIndex(3);
            ref.read(selectedNavIndexProvider.notifier).setIndex(7);
          },
          style: IconButton.styleFrom(
            backgroundColor: DojoHomeColors.card,
            foregroundColor: DojoHomeColors.gold,
            shape: const CircleBorder(
              side: BorderSide(color: DojoHomeColors.cardBorder),
            ),
          ),
          icon: const Icon(Icons.account_circle_outlined, size: 26),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Logout',
      child: SizedBox(
        width: 44,
        height: 44,
        child: IconButton(
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: DojoHomeColors.card,
            foregroundColor: DojoHomeColors.red,
            shape: const CircleBorder(
              side: BorderSide(color: DojoHomeColors.cardBorder),
            ),
          ),
          icon: const Icon(Icons.logout_rounded, size: 22),
        ),
      ),
    );
  }
}

class _StatScroller extends ConsumerWidget {
  const _StatScroller();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainingState = ref.watch(dojoTrainingControllerProvider);
    final analytics = trainingState.asData?.value.analytics;
    final stats = _statsFor(analytics);

    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: stats.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final stat = stats[index];
          return DojoStatCard(
            icon: stat.icon,
            value: stat.value,
            label: stat.label,
            accent: stat.accent,
            badge: stat.badge,
          );
        },
      ),
    );
  }
}

class _QuickActionsGrid extends ConsumerWidget {
  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (context, index) {
        final action = _actions[index];
        return DojoActionTile(
          icon: action.icon,
          title: action.title,
          subtitle: action.subtitle,
          color: action.color,
          iconBackground: action.iconBackground,
          onTap: () => _handleActionTap(ref, index),
        );
      },
    );
  }

  void _handleActionTap(WidgetRef ref, int index) {
    switch (index) {
      case 0:
        ref.read(selectedNavIndexProvider.notifier).setIndex(1);
        ref.read(addStudentFormIntentProvider.notifier).requestOpen();
        break;
      case 1:
        ref.read(selectedNavIndexProvider.notifier).setIndex(2);
        break;
      case 2:
        ref.read(selectedNavIndexProvider.notifier).setIndex(3);
        break;
      default:
        break;
    }
  }
}

class _TodayScheduleSection extends ConsumerWidget {
  const _TodayScheduleSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainingState = ref.watch(dojoTrainingControllerProvider);
    final todayBatches = trainingState.asData?.value.batches
        .where((batch) => batch.days.contains(_batchDayIndex(DateTime.now())))
        .toList();
    todayBatches?.sort((left, right) {
      final leftMinutes = left.startTime.hour * 60 + left.startTime.minute;
      final rightMinutes = right.startTime.hour * 60 + right.startTime.minute;
      return leftMinutes.compareTo(rightMinutes);
    });
    final batches = todayBatches ?? const <TrainingBatch>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DojoHomeSectionHeader(
          title: 'Today at the Dojo',
          trailing: trainingState.isLoading ? 'Loading' : '${batches.length}',
        ),
        const SizedBox(height: 12),
        if (trainingState.hasError)
          _HomeInfoCard(
            icon: Icons.error_outline,
            message: trainingState.error.toString(),
          )
        else if (trainingState.isLoading)
          const _HomeInfoCard(
            icon: Icons.hourglass_top_rounded,
            message: 'Loading today schedule...',
          )
        else if (batches.isEmpty)
          const _HomeInfoCard(
            icon: Icons.event_busy_outlined,
            message: 'No batches are scheduled today.',
          )
        else
          for (final batch in batches.take(3)) ...[
            DojoScheduleTile(
              time: formatTimeOfDay(batch.startTime),
              title: batch.name,
              students: '${batch.studentCount} students',
              highlight: batches.indexOf(batch) == 0,
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _HomeInfoCard extends StatelessWidget {
  const _HomeInfoCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return DojoHomeCard(
      child: Row(
        children: [
          Icon(icon, color: DojoHomeColors.gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: DojoHomeColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DueFeesAlert extends ConsumerWidget {
  const _DueFeesAlert();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesDue = ref
        .watch(dojoTrainingControllerProvider)
        .asData
        ?.value
        .analytics
        .feesDue;
    final message = switch (feesDue) {
      null => 'Loading pending dues...',
      0 => 'No students have pending dues.',
      _ => '$feesDue students have pending dues.',
    };

    return DojoHomeCard(
      borderColor: DojoHomeColors.red.withValues(alpha: 0.58),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const GlowIcon(
            icon: Icons.warning_amber_rounded,
            color: DojoHomeColors.red,
            background: DojoHomeColors.redWash,
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Due Fees Alert',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: DojoHomeColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 38,
            child: ElevatedButton(
              onPressed: () =>
                  ref.read(selectedNavIndexProvider.notifier).setIndex(4),
              style: ElevatedButton.styleFrom(
                backgroundColor: DojoHomeColors.red,
                foregroundColor: DojoHomeColors.text,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Review'),
            ),
          ),
        ],
      ),
    );
  }
}

List<_HomeStat> _statsFor(DojoHomeAnalytics? analytics) {
  final totalStudents = analytics?.totalStudents;
  final activeStudents = analytics?.activeStudents;
  final todayAttendance = analytics?.todayAttendance;
  final feesDue = analytics?.feesDue;

  return [
    _HomeStat(
      icon: Icons.groups_2_outlined,
      value: _statValue(totalStudents),
      label: 'Total Students',
      accent: DojoHomeColors.gold,
      badge: 'Students',
    ),
    _HomeStat(
      icon: Icons.person_add_alt_1_outlined,
      value: _statValue(activeStudents),
      label: 'Active Students',
      accent: DojoHomeColors.green,
      badge: 'Live',
    ),
    _HomeStat(
      icon: Icons.fact_check_outlined,
      value: _statValue(todayAttendance),
      label: 'Today Present',
      accent: DojoHomeColors.gold,
    ),
    _HomeStat(
      icon: Icons.currency_rupee,
      value: _statValue(feesDue),
      label: 'Fees Due',
      accent: DojoHomeColors.red,
    ),
  ];
}

String _statValue(int? value) => value == null ? '--' : '$value';

int _batchDayIndex(DateTime date) {
  return date.weekday == DateTime.sunday ? 0 : date.weekday;
}

const _actions = <_HomeAction>[
  _HomeAction(
    icon: Icons.person_add_alt_1_outlined,
    title: 'Add Student',
    subtitle: 'Register a new student',
    color: DojoHomeColors.gold,
    iconBackground: DojoHomeColors.goldWash,
  ),
  _HomeAction(
    icon: Icons.check_circle_outline,
    title: 'Mark Attendance',
    subtitle: 'Fast dojo attendance',
    color: DojoHomeColors.green,
    iconBackground: DojoHomeColors.greenWash,
  ),
  _HomeAction(
    icon: Icons.paid_outlined,
    title: 'Collect Fee',
    subtitle: 'Record payment',
    color: DojoHomeColors.gold,
    iconBackground: DojoHomeColors.goldWash,
  ),
  _HomeAction(
    icon: Icons.workspace_premium_outlined,
    title: 'Belt Promotion',
    subtitle: 'Promote student belt',
    color: DojoHomeColors.red,
    iconBackground: DojoHomeColors.redWash,
  ),
  _HomeAction(
    icon: Icons.receipt_long_outlined,
    title: 'Generate Certificate',
    subtitle: 'Create dojo certificate',
    color: DojoHomeColors.text,
    iconBackground: Color(0x304E4E4E),
  ),
  _HomeAction(
    icon: Icons.bar_chart_outlined,
    title: 'View Reports',
    subtitle: 'Analytics and insights',
    color: DojoHomeColors.muted,
    iconBackground: DojoHomeColors.grayWash,
  ),
];

class _HomeStat {
  const _HomeStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
    this.badge,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;
  final String? badge;
}

class _HomeAction {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconBackground,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconBackground;
}
