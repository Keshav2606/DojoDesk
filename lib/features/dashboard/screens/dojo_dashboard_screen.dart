import 'package:flutter/material.dart';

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
                    children: const [
                      _HomeHeader(),
                      SizedBox(height: 18),
                      _StatScroller(),
                      SizedBox(height: 22),
                      DojoHomeSectionHeader(
                        title: 'Quick Actions',
                        showAccent: true,
                      ),
                      SizedBox(height: 12),
                      _QuickActionsGrid(),
                      SizedBox(height: 20),
                      DojoHomeSectionHeader(
                        title: 'Today at the Dojo',
                        trailing: '2 upcoming',
                      ),
                      SizedBox(height: 12),
                      DojoScheduleTile(
                        time: '5:30 PM',
                        title: 'Evening Kumite Batch',
                        students: '18 students',
                        highlight: true,
                      ),
                      SizedBox(height: 10),
                      DojoScheduleTile(
                        time: '7:00 PM',
                        title: 'Beginner Kyu Batch',
                        students: '12 students',
                        highlight: false,
                      ),
                      SizedBox(height: 18),
                      _DueFeesAlert(),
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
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
                      'Osu, Sensei',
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
              Text(
                'Shubham Dojo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: DojoHomeColors.gold,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateTime.now().day.toString(),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: DojoHomeColors.muted,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Today',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: DojoHomeColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: DojoHomeColors.card,
            border: Border.all(color: DojoHomeColors.cardBorder),
          ),
          child: const Icon(
            Icons.account_circle_outlined,
            color: DojoHomeColors.gold,
            size: 26,
          ),
        ),
      ],
    );
  }
}

class _StatScroller extends StatelessWidget {
  const _StatScroller();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _stats.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final stat = _stats[index];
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

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context) {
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
        );
      },
    );
  }
}

class _DueFeesAlert extends StatelessWidget {
  const _DueFeesAlert();

  @override
  Widget build(BuildContext context) {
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
                  '8 students have pending dues this week.',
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
              onPressed: () {},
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

const _stats = <_HomeStat>[
  _HomeStat(
    icon: Icons.groups_2_outlined,
    value: '48',
    label: 'Total Students',
    accent: DojoHomeColors.gold,
    badge: 'Students',
  ),
  _HomeStat(
    icon: Icons.person_add_alt_1_outlined,
    value: '42',
    label: 'Active Students',
    accent: DojoHomeColors.green,
    badge: 'Live',
  ),
  _HomeStat(
    icon: Icons.fact_check_outlined,
    value: '35',
    label: 'Today',
    accent: DojoHomeColors.gold,
  ),
  _HomeStat(
    icon: Icons.currency_rupee,
    value: '8',
    label: 'Fees Due',
    accent: DojoHomeColors.red,
  ),
];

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
