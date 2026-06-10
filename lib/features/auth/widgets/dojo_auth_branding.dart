import 'package:flutter/material.dart';

class DojoAuthColors {
  static const ink = Color(0xFF171717);
  static const panel = Color(0xFF252321);
  static const panelSoft = Color(0xFF2B2927);
  static const field = Color(0xFF22211F);
  static const line = Color(0xFF343434);
  static const gold = Color(0xFFD2A548);
  static const crimson = Color(0xFFB40000);
  static const crimsonBorder = Color(0xFF743027);
  static const crimsonGlow = Color(0x338D1D18);
}

class DojoAuthAssets {
  static const launcherIcon = 'assets/images/dojo-launcher-icon.png';
}

class DojoDeskSeal extends StatelessWidget {
  const DojoDeskSeal({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: DojoAuthColors.panel,
        border: Border.all(color: DojoAuthColors.gold.withValues(alpha: 0.55)),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA050505),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Center(
        child: ClipOval(
          child: Container(
            width: size * 0.72,
            height: size * 0.72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: DojoAuthColors.gold.withValues(alpha: 0.38),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              DojoAuthAssets.launcherIcon,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }
}

class DojoSunMark extends StatelessWidget {
  const DojoSunMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: DojoAuthColors.panel,
        border: Border.all(color: DojoAuthColors.gold.withValues(alpha: 0.52)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99070707),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: ClipOval(
          child: Image.asset(
            DojoAuthAssets.launcherIcon,
            width: 46,
            height: 46,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
