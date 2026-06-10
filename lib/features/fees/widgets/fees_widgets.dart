import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';

class FinanceHeader extends StatelessWidget {
  const FinanceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dojo Finance',
                style: type.screenTitle.copyWith(color: DojoHomeColors.text),
              ),
              const SizedBox(height: 5),
              Text(
                'Fee Overview — June 2025',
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
          child: const Icon(
            Icons.settings_outlined,
            color: DojoHomeColors.gold,
            size: 18,
          ),
        ),
      ],
    );
  }
}

class CollectionOverviewCard extends StatelessWidget {
  const CollectionOverviewCard({
    super.key,
    required this.collectedThisMonth,
    required this.pendingDues,
    required this.overdueAmount,
  });

  final String collectedThisMonth;
  final String pendingDues;
  final String overdueAmount;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return DojoHomeCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFD14B43),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Collected This Month',
            style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            collectedThisMonth,
            style: type.screenTitle.copyWith(
              color: DojoHomeColors.green,
              fontSize: 23,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FinanceMiniMetric(
                  label: 'Pending Dues',
                  value: pendingDues,
                  color: const Color(0xFFFFB22E),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FinanceMiniMetric(
                  label: 'Overdue',
                  value: overdueAmount,
                  color: const Color(0xFFFF4A3F),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FinanceMiniMetric extends StatelessWidget {
  const FinanceMiniMetric({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: DojoHomeColors.background.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DojoHomeColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: type.badge.copyWith(color: color)),
          const SizedBox(height: 7),
          Text(
            value,
            style: type.cardTitle.copyWith(color: DojoHomeColors.text),
          ),
        ],
      ),
    );
  }
}

class FinanceCountCard extends StatelessWidget {
  const FinanceCountCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Expanded(
      child: DojoHomeCard(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: type.screenTitle.copyWith(
                      color: DojoHomeColors.text,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            GlowIcon(
              icon: icon,
              color: color,
              background: color.withValues(alpha: 0.16),
              size: 34,
            ),
          ],
        ),
      ),
    );
  }
}

class FinanceSectionHeader extends StatelessWidget {
  const FinanceSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return Row(
      children: [
        Container(
          width: 3,
          height: 22,
          decoration: BoxDecoration(
            color: const Color(0xFFFF5A45),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 0),
        Container(
          width: 14,
          height: 22,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: DojoHomeColors.red.withValues(alpha: 0.75),
              ),
            ),
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(999),
            ),
          ),
        ),
        Text(title, style: type.cardTitle.copyWith(color: DojoHomeColors.text)),
      ],
    );
  }
}

class FinanceActionCard extends StatelessWidget {
  const FinanceActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: DojoHomeCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlowIcon(
              icon: icon,
              color: color,
              background: color.withValues(alpha: 0.15),
              size: 38,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: type.cardMeta.copyWith(
                color: DojoHomeColors.text,
                height: 1.22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DueFeeTile extends StatelessWidget {
  const DueFeeTile({
    super.key,
    required this.name,
    required this.kind,
    required this.invoiceNo,
    required this.amount,
    required this.dueDate,
    required this.isOverdue,
    required this.onCollect,
  });

  final String name;
  final String kind;
  final String invoiceNo;
  final String amount;
  final String dueDate;
  final bool isOverdue;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    final accent = isOverdue ? DojoHomeColors.red : DojoHomeColors.gold;
    return DojoHomeCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: accent.withValues(alpha: isOverdue ? 0.54 : 0.28),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.cardTitle.copyWith(color: DojoHomeColors.text),
                ),
                const SizedBox(height: 5),
                Text(
                  '$kind • $invoiceNo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
                ),
                const SizedBox(height: 5),
                Text(dueDate, style: type.cardMeta.copyWith(color: accent)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: type.cardTitle.copyWith(color: accent)),
              const SizedBox(height: 8),
              SizedBox(
                height: 32,
                child: ElevatedButton(
                  onPressed: onCollect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DojoHomeColors.red,
                    foregroundColor: DojoHomeColors.text,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: type.badge,
                  ),
                  child: const Text('Collect'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecentPaymentTile extends StatelessWidget {
  const RecentPaymentTile({
    super.key,
    required this.name,
    required this.kind,
    required this.amount,
    required this.date,
  });

  final String name;
  final String kind;
  final String amount;
  final String date;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).extension<DojoTypography>()!;
    return DojoHomeCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: type.cardTitle.copyWith(color: DojoHomeColors.text),
                ),
                const SizedBox(height: 5),
                Text(
                  kind,
                  style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: type.cardTitle.copyWith(color: DojoHomeColors.green),
              ),
              const SizedBox(height: 5),
              Text(
                date,
                style: type.cardMeta.copyWith(color: DojoHomeColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
