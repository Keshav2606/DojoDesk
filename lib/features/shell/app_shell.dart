import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/dojo_constants.dart';
import '../../core/providers/app_state.dart';
import '../attendance/screens/attendance_screen.dart';
import '../batches/screens/batch_list_screen.dart';
import '../belt_exams/screens/belt_exams_screen.dart';
import '../certificates/screens/certificate_preview_screen.dart';
import '../dashboard/screens/dojo_dashboard_screen.dart';
import '../dashboard/widgets/dojo_home_widgets.dart';
import '../fees/screens/fees_screen.dart';
import '../settings/screens/settings_screen.dart';
import '../students/screens/students_screen.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _mobileItems = <_NavItem>[
    _NavItem('Dojo', Icons.home_outlined, Icons.home),
    _NavItem('Batches', Icons.calendar_month_outlined, Icons.calendar_month),
    _NavItem('Students', Icons.groups_2_outlined, Icons.groups_2),
    _NavItem('Attendance', Icons.fact_check_outlined, Icons.fact_check),
    _NavItem('Fees', Icons.receipt_long_outlined, Icons.receipt_long),
  ];

  static const _wideItems = <_NavItem>[
    _NavItem('Dojo Dashboard', Icons.home_outlined, Icons.home),
    _NavItem('Batches', Icons.calendar_month_outlined, Icons.calendar_month),
    _NavItem('Students', Icons.groups_2_outlined, Icons.groups_2),
    _NavItem('Attendance', Icons.fact_check_outlined, Icons.fact_check),
    _NavItem('Fees', Icons.receipt_long_outlined, Icons.receipt_long),
    _NavItem('Belt Exams', Icons.military_tech_outlined, Icons.military_tech),
    _NavItem(
      'Certificates',
      Icons.workspace_premium_outlined,
      Icons.workspace_premium,
    ),
    _NavItem('Settings', Icons.settings_outlined, Icons.settings),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= dojoLargeScreenWidth;
        return isWide
            ? _WideShell(items: _wideItems)
            : _MobileShell(items: _mobileItems);
      },
    );
  }
}

class _MobileShell extends ConsumerWidget {
  const _MobileShell({required this.items});

  final List<_NavItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref
        .watch(selectedNavIndexProvider)
        .clamp(0, items.length - 1);
    return Scaffold(
      body: _mobileScreenFor(selected),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: DojoHomeColors.background,
          border: Border(top: BorderSide(color: DojoHomeColors.cardBorder)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: DojoHomeColors.background,
            indicatorColor: Colors.transparent,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return IconThemeData(
                color: isSelected ? DojoHomeColors.gold : DojoHomeColors.muted,
                size: 25,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return TextStyle(
                color: isSelected ? DojoHomeColors.gold : DojoHomeColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              );
            }),
          ),
          child: NavigationBar(
            height: 64,
            elevation: 0,
            selectedIndex: selected,
            onDestinationSelected: (index) {
              ref.read(selectedNavIndexProvider.notifier).setIndex(index);
            },
            destinations: [
              for (final item in items)
                NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: item.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideShell extends ConsumerWidget {
  const _WideShell({required this.items});

  final List<_NavItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref
        .watch(selectedNavIndexProvider)
        .clamp(0, items.length - 1);
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selected,
            extended: true,
            onDestinationSelected: (index) {
              ref.read(selectedNavIndexProvider.notifier).setIndex(index);
            },
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Icon(Icons.sports_martial_arts, size: 34),
            ),
            destinations: [
              for (final item in items)
                NavigationRailDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: Text(item.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _wideScreenFor(selected)),
        ],
      ),
    );
  }
}

Widget _mobileScreenFor(int index) {
  return switch (index) {
    0 => const DojoDashboardScreen(),
    1 => const BatchListScreen(),
    2 => const StudentsScreen(),
    3 => const AttendanceScreen(),
    _ => const FeesScreen(),
  };
}

Widget _wideScreenFor(int index) {
  return switch (index) {
    0 => const DojoDashboardScreen(),
    1 => const BatchListScreen(),
    2 => const StudentsScreen(),
    3 => const AttendanceScreen(),
    4 => const FeesScreen(),
    5 => const BeltExamsScreen(),
    6 => const CertificatePreviewScreen(),
    _ => const SettingsScreen(),
  };
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static const _items = <_NavItem>[
    _NavItem('Batches', Icons.calendar_month_outlined, Icons.calendar_month),
    _NavItem('Belt Exams', Icons.military_tech_outlined, Icons.military_tech),
    _NavItem(
      'Certificates',
      Icons.workspace_premium_outlined,
      Icons.workspace_premium,
    ),
    _NavItem('Settings', Icons.settings_outlined, Icons.settings),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref
        .watch(selectedMoreIndexProvider)
        .clamp(0, _items.length - 1);
    final content = switch (selected) {
      0 => const BatchListScreen(showHeader: false),
      1 => const BeltExamsScreen(showHeader: false),
      2 => const CertificatePreviewScreen(showHeader: false),
      _ => const SettingsScreen(showHeader: false),
    };

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: SizedBox(
            height: 86,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              scrollDirection: Axis.horizontal,
              itemCount: _items.length,
              separatorBuilder: (context, separatorIndex) =>
                  const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _items[index];
                final isSelected = selected == index;
                return ChoiceChip(
                  selected: isSelected,
                  avatar: Icon(
                    isSelected ? item.selectedIcon : item.icon,
                    size: 18,
                  ),
                  label: Text(item.label),
                  onSelected: (_) {
                    ref
                        .read(selectedMoreIndexProvider.notifier)
                        .setIndex(index);
                  },
                );
              },
            ),
          ),
        ),
        Expanded(child: content),
      ],
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
