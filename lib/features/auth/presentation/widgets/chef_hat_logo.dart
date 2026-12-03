import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/cocinaya_logo.dart';

class ChefHatLogo extends StatelessWidget {
  const ChefHatLogo({super.key, this.size = 110, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if (showWordmark) {
      return CocinayaLogo(
        variant: CocinayaLogoVariant.stacked,
        height: size * 1.25,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.brandOrange.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: CocinayaLogo(
          variant: CocinayaLogoVariant.mark,
          height: size * 0.56,
        ),
      ),
    );
  }
}
