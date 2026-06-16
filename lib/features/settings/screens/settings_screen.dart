import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_state.dart';
import '../../../core/widgets/dojo_components.dart';
import '../../academy/controllers/current_academy_controller.dart';
import '../../academy/models/academy_summary.dart';
import '../../auth/controllers/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final academyState = ref.watch(currentAcademyControllerProvider);

    return AppScaffold(
      title: 'Settings',
      subtitle: showHeader
          ? 'Profile, academy preferences, policies, and account actions.'
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          academyState.when(
            data: (academy) => _ProfileSummaryCard(academy: academy),
            loading: () => const _SettingsInfoCard(
              icon: Icons.hourglass_top_rounded,
              title: 'Loading profile',
              subtitle: 'Fetching your academy details.',
            ),
            error: (_, _) => const _SettingsInfoCard(
              icon: Icons.error_outline,
              title: 'Profile unavailable',
              subtitle: 'We could not load your academy profile right now.',
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Academy Profile'),
          const SizedBox(height: 12),
          academyState.maybeWhen(
            data: (academy) => ResponsiveGrid(
              minItemWidth: 220,
              children: [
                _DetailCard(
                  icon: Icons.storefront_outlined,
                  label: 'Academy',
                  value: academy?.name ?? 'Not linked',
                ),
                _DetailCard(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Role',
                  value: _roleLabel(academy?.role),
                ),
                _DetailCard(
                  icon: Icons.call_outlined,
                  label: 'Phone',
                  value: academy?.phone ?? 'Not added',
                ),
                _DetailCard(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: academy?.address ?? 'Not added',
                ),
              ],
            ),
            orElse: () => const _SettingsInfoCard(
              icon: Icons.storefront_outlined,
              title: 'Academy details',
              subtitle: 'Academy information appears here after loading.',
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Operational Settings'),
          const SizedBox(height: 12),
          const _SettingsTile(
            icon: Icons.currency_rupee,
            title: 'Fee settings',
            subtitle: 'Monthly fees, admission fees, exam fees, and receipts.',
          ),
          const _SettingsTile(
            icon: Icons.workspace_premium_outlined,
            title: 'Belt levels',
            subtitle: 'Manage Kyu and Dan progression for the academy.',
          ),
          const _SettingsTile(
            icon: Icons.card_membership_outlined,
            title: 'Certificate settings',
            subtitle: 'Certificate format, signature, and branding assets.',
          ),
          const _SettingsTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Attendance, fee due, and batch reminder preferences.',
          ),
          const SizedBox(height: 12),
          const SectionHeader(title: 'Legal And Support'),
          const SizedBox(height: 12),
          const _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy policy',
            subtitle: 'How DojoDesk handles academy and student data.',
          ),
          const _SettingsTile(
            icon: Icons.description_outlined,
            title: 'Terms & conditions',
            subtitle: 'Usage terms for academy administrators and staff.',
          ),
          const _SettingsTile(
            icon: Icons.help_outline_rounded,
            title: 'Help and support',
            subtitle: 'Contact support or review frequently asked questions.',
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _signOut(ref),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(WidgetRef ref) async {
    await ref.read(authControllerProvider.notifier).signOut();
    ref.read(selectedNavIndexProvider.notifier).setIndex(0);
    ref.read(selectedMoreIndexProvider.notifier).setIndex(0);
    ref.read(appStageProvider.notifier).setStage(AppStage.login);
  }

  static String _roleLabel(String? role) {
    if (role == null || role.isEmpty) return 'Not assigned';
    return role
        .split('_')
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  const _ProfileSummaryCard({required this.academy});

  final AcademySummary? academy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileName = academy?.userFullName ?? 'Sensei';
    final profileEmail = academy?.userEmail ?? 'No email available';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: theme.colorScheme.secondaryContainer,
              foregroundColor: theme.colorScheme.onSecondaryContainer,
              child: Text(
                _initials(profileName),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    profileEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (academy?.userPhone != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      academy!.userPhone!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) return 'S';
    return parts.map((part) => part[0].toUpperCase()).join();
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.tertiary),
            const Spacer(),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsInfoCard extends StatelessWidget {
  const _SettingsInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {},
      ),
    );
  }
}
