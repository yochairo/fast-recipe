import 'package:fast_recipe/core/theme/theme.dart';
import 'package:fast_recipe/core/widgets/cocinaya_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme & CocinayaLogo', () {
    test('light and dark themes carry brand-aligned colors', () {
      final light = AppTheme.lightTheme.extension<AppColorsExtension>()!;
      final dark = AppTheme.darkTheme.extension<AppColorsExtension>()!;

      expect(light.background, AppColors.brandCream);
      expect(light.surfaceVariant, AppColors.brandOat);
      expect(light.primary, AppColors.brandGreen);
      expect(light.accent, AppColors.brandOrange);
      expect(light.highlight, AppColors.brandGold);
      expect(light.text, AppColors.brandEspresso);
      expect(light.brandOrange, AppColors.brandOrange);
      expect(light.brandGreen, AppColors.brandGreen);

      expect(dark.accent, AppColors.brandOrange);
      expect(dark.highlight, AppColors.brandGold);
      expect(dark.text, AppColors.brandCream);
      expect(dark.brandOrange, AppColors.brandOrange);
      expect(dark.brandWordmark, isNot(equals(light.brandWordmark)));
    });

    testWidgets('CocinayaLogo selects light and dark assets by brightness', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: CocinayaLogo(variant: CocinayaLogoVariant.horizontal),
          ),
        ),
      );

      final lightImg = tester.widget<Image>(find.byType(Image));
      expect(
        (lightImg.image as AssetImage).assetName,
        'assets/images/logo_horizontal_light.png',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const Scaffold(
            body: CocinayaLogo(variant: CocinayaLogoVariant.horizontal),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final darkImg = tester.widget<Image>(find.byType(Image));
      expect(
        (darkImg.image as AssetImage).assetName,
        'assets/images/logo_horizontal_dark.png',
      );
    });
  });
}
