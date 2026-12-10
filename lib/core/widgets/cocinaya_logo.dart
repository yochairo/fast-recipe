import 'package:flutter/material.dart';

enum CocinayaLogoVariant { stacked, horizontal, wordmark, mark }

class CocinayaLogo extends StatelessWidget {
  const CocinayaLogo({
    super.key,
    this.variant = CocinayaLogoVariant.stacked,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.forceBrightness,
  });

  final CocinayaLogoVariant variant;
  final double? height;
  final double? width;
  final BoxFit fit;
  final Brightness? forceBrightness;

  @override
  Widget build(BuildContext context) {
    final isDark =
        (forceBrightness ?? Theme.of(context).brightness) == Brightness.dark;

    final assetPath = switch (variant) {
      CocinayaLogoVariant.stacked =>
        isDark
            ? 'assets/images/logo_stacked_dark.png'
            : 'assets/images/logo_stacked_light.png',
      CocinayaLogoVariant.horizontal =>
        isDark
            ? 'assets/images/logo_horizontal_dark.png'
            : 'assets/images/logo_horizontal_light.png',
      CocinayaLogoVariant.wordmark =>
        isDark
            ? 'assets/images/logo_wordmark_dark.png'
            : 'assets/images/logo_wordmark_light.png',
      CocinayaLogoVariant.mark => 'assets/images/logo_mark.png',
    };

    return Image.asset(
      assetPath,
      height: height,
      width: width,
      fit: fit,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'cocinaYa',
    );
  }
}
