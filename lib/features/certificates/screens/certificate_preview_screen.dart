import 'package:flutter/material.dart';

import '../../../core/widgets/dojo_components.dart';

class CertificatePreviewScreen extends StatelessWidget {
  const CertificatePreviewScreen({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: showHeader ? 'Certificates' : 'More',
      subtitle: showHeader
          ? 'Honor student progress with premium dojo certificates.'
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Certificate Templates',
            subtitle:
                'Belt promotion, participation, and achievement certificates.',
          ),
          const SizedBox(height: 12),
          ResponsiveGrid(
            minItemWidth: 220,
            children: const [
              _TemplateCard(
                title: 'Belt Promotion Certificate',
                icon: Icons.workspace_premium_outlined,
              ),
              _TemplateCard(
                title: 'Participation Certificate',
                icon: Icons.card_membership_outlined,
              ),
              _TemplateCard(
                title: 'Achievement Certificate',
                icon: Icons.emoji_events_outlined,
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'PDF Preview'),
          const SizedBox(height: 12),
          const CertificatePreviewCard(),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              DojoPrimaryButton(
                label: 'Export PDF',
                icon: Icons.picture_as_pdf_outlined,
                onPressed: () {},
              ),
              DojoSecondaryButton(
                label: 'Share Certificate',
                icon: Icons.ios_share_outlined,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.title, required this.icon});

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
            Icon(icon, size: 32),
            const Spacer(),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Dojo logo, subtle border, certificate number, and Sensei signature.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
