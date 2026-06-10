import 'package:flutter/material.dart';

class DojoHomeColors {
  static const background = Color(0xFF161717);
  static const card = Color(0xFF282828);
  static const cardBorder = Color(0xFF3A3A3A);
  static const text = Color(0xFFF7F3EF);
  static const muted = Color(0xFFA9B9D0);
  static const gold = Color(0xFFD4A72C);
  static const goldWash = Color(0x263F351F);
  static const red = Color(0xFFD80B13);
  static const redWash = Color(0x24331616);
  static const green = Color(0xFF00C78E);
  static const greenWash = Color(0x1F00C78E);
  static const grayWash = Color(0x223A4049);
}

class DojoHomeCard extends StatelessWidget {
  const DojoHomeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderColor = DojoHomeColors.cardBorder,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: DojoHomeColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

class DojoHomeSectionHeader extends StatelessWidget {
  const DojoHomeSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.showAccent = false,
  });

  final String title;
  final String? trailing;
  final bool showAccent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showAccent) ...[
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: DojoHomeColors.red,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: DojoHomeColors.text,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (showAccent) ...[
          const SizedBox(width: 10),
          const Expanded(
            child: Divider(color: DojoHomeColors.cardBorder, thickness: 1),
          ),
        ] else
          const Spacer(),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          Text(
            trailing!,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: DojoHomeColors.muted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }
}

class GlowIcon extends StatelessWidget {
  const GlowIcon({
    super.key,
    required this.icon,
    required this.color,
    this.background,
    this.size = 42,
  });

  final IconData icon;
  final Color color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background ?? color.withValues(alpha: 0.16),
      ),
      child: Icon(icon, color: color, size: size * 0.44),
    );
  }
}

class DojoStatCard extends StatelessWidget {
  const DojoStatCard({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: DojoHomeCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 22),
                const Spacer(),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge!,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: DojoHomeColors.text,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: DojoHomeColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DojoActionTile extends StatelessWidget {
  const DojoActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.iconBackground,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color? iconBackground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: DojoHomeCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlowIcon(
              icon: icon,
              color: color,
              background: iconBackground,
              size: 40,
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: DojoHomeColors.text,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: DojoHomeColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DojoScheduleTile extends StatelessWidget {
  const DojoScheduleTile({
    super.key,
    required this.time,
    required this.title,
    required this.students,
    required this.highlight,
  });

  final String time;
  final String title;
  final String students;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final badgeColor = highlight
        ? DojoHomeColors.gold
        : DojoHomeColors.text.withValues(alpha: 0.84);
    final badgeBackground = highlight
        ? DojoHomeColors.gold.withValues(alpha: 0.13)
        : DojoHomeColors.grayWash;

    return DojoHomeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: badgeBackground,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              students,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
