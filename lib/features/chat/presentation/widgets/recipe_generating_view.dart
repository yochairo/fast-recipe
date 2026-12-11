import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ads/ad_banner_widget.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/cocinaya_logo.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../balance/presentation/state/balance_providers.dart';

class RecipeGeneratingView extends ConsumerWidget {
  const RecipeGeneratingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final balance = ref.watch(balanceNotifierProvider).valueOrNull;
    final roleId =
        balance?.roleId ??
        ref.watch(authNotifierProvider).valueOrNull?.roleId ??
        1;
    final shouldShowAds = balance?.shouldShowAds ?? (roleId == 1);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: colors.accent,
                  ),
                ),
                const CocinayaLogo(
                  variant: CocinayaLogoVariant.mark,
                  height: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.generatingRecipeTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.generatingRecipeSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: colors.secondary,
            ),
          ),
          const Spacer(),
          if (shouldShowAds) const AdBannerWidget(),
        ],
      ),
    );
  }
}
