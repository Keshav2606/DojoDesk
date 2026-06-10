import 'package:flutter/material.dart';

import '../../../core/constants/dojo_constants.dart';
import '../../../core/widgets/dojo_components.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: showHeader ? 'Dojo Settings' : 'More',
      subtitle: showHeader
          ? 'Profile, fee settings, belt levels, certificates, and theme.'
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Dojo Profile',
            subtitle:
                'Core identity used across receipts, certificates, and reminders.',
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              _SettingField(
                label: 'Dojo name',
                value: DojoCopy.dojoName,
                icon: Icons.storefront_outlined,
              ),
              _SettingField(
                label: 'Sensei name',
                value: 'Sensei Rajan Iyer',
                icon: Icons.sports_martial_arts,
              ),
              _SettingField(
                label: 'Contact number',
                value: '+91 98765 00112',
                icon: Icons.call_outlined,
              ),
              _SettingField(
                label: 'Address',
                value: 'Kothrud, Pune',
                icon: Icons.location_on_outlined,
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Brand Assets'),
          const SizedBox(height: 12),
          ResponsiveGrid(
            minItemWidth: 240,
            children: const [
              _AssetCard(title: 'Dojo Logo', icon: Icons.image_outlined),
              _AssetCard(title: 'Sensei Signature', icon: Icons.draw_outlined),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Operational Settings'),
          const SizedBox(height: 12),
          const _SettingsTile(
            icon: Icons.currency_rupee,
            title: 'Fee settings',
            subtitle:
                'Monthly Fee, Admission Fee, Belt Exam Fee, Gi / Uniform Fee.',
          ),
          const _SettingsTile(
            icon: Icons.workspace_premium_outlined,
            title: 'Belt levels',
            subtitle:
                'White, Yellow, Orange, Green, Blue, Brown, Black; Kyu / Dan ready.',
          ),
          const _SettingsTile(
            icon: Icons.card_membership_outlined,
            title: 'Certificate settings',
            subtitle:
                'Certificate number format, border style, signature placement.',
          ),
          const _SettingsTile(
            icon: Icons.backup_outlined,
            title: 'Backup / restore',
            subtitle: 'Prepared for Supabase export workflow after MVP.',
          ),
          const _SettingsTile(
            icon: Icons.contrast_outlined,
            title: 'App theme',
            subtitle: 'Light and dark mode follow device setting.',
          ),
        ],
      ),
    );
  }
}

class _SettingField extends StatelessWidget {
  const _SettingField({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 340,
      child: TextField(
        controller: TextEditingController(text: value),
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 34),
            const Spacer(),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DojoSecondaryButton(
              label: 'Upload',
              icon: Icons.upload_outlined,
              onPressed: () {},
            ),
          ],
        ),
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
      ),
    );
  }
}
