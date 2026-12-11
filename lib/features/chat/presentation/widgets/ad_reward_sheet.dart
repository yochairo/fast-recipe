import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/rewarded_ad_service.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../balance/presentation/state/balance_providers.dart';

/// Bottom sheet shown when the user has no recipe credits left.
///
/// Preloads an AdMob [RewardedAd] and grants +1 recipe credit upon completion.
class AdRewardSheet extends ConsumerStatefulWidget {
  const AdRewardSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AdRewardSheet(),
    );
    return result ?? false;
  }

  @override
  ConsumerState<AdRewardSheet> createState() => _AdRewardSheetState();
}

class _AdRewardSheetState extends ConsumerState<AdRewardSheet> {
  final RewardedAdLoader _adLoader = RewardedAdLoader();
  bool _isAdLoading = true;
  bool _adLoadFailed = false;
  bool _isClaiming = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  @override
  void dispose() {
    _adLoader.dispose();
    super.dispose();
  }

  Future<void> _loadAd() async {
    setState(() {
      _isAdLoading = true;
      _adLoadFailed = false;
    });

    final adUnitId = ref.read(adConfigProvider).rewardedAdUnitId;
    final loaded = await _adLoader.load(adUnitId);
    if (!mounted) return;

    setState(() {
      _isAdLoading = false;
      _adLoadFailed = !loaded;
      if (!loaded) {
        _errorText ??= ref.read(l10nProvider).adLoadFailed;
      }
    });
  }

  Future<void> _onWatchAdPressed() async {
    if (_isClaiming || _isAdLoading) return;
    if (_adLoadFailed || !_adLoader.isReady) {
      setState(() => _errorText = null);
      await _loadAd();
      return;
    }

    setState(() {
      _isClaiming = true;
      _errorText = null;
    });

    final outcome = await _adLoader.show();
    if (!mounted) return;

    final l10n = ref.read(l10nProvider);
    switch (outcome) {
      case RewardedAdOutcome.earned:
        await _grantCredit();
      case RewardedAdOutcome.dismissedWithoutReward:
        setState(() {
          _isClaiming = false;
          _errorText = l10n.adNotCompleted;
        });
        _loadAd();
      case RewardedAdOutcome.failedToLoad:
      case RewardedAdOutcome.failedToShow:
        setState(() {
          _isClaiming = false;
          _adLoadFailed = true;
          _errorText = l10n.adLoadFailed;
        });
    }
  }

  Future<void> _grantCredit() async {
    setState(() {
      _isClaiming = true;
      _errorText = null;
    });

    try {
      await ref.read(balanceNotifierProvider.notifier).grantAdReward();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      final l10n = ref.read(l10nProvider);
      setState(() {
        _isClaiming = false;
        _errorText = l10n.adRewardError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);

    final isBusy = _isClaiming || _isAdLoading;
    final buttonLabel = _isAdLoading
        ? l10n.adLoading
        : _adLoadFailed
        ? l10n.adRetryButton
        : l10n.watchAdForRecipe;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.noCreditsTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noCreditsSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: colors.secondary,
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 14),
              Text(
                _errorText!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isBusy ? null : _onWatchAdPressed,
                icon: isBusy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        _adLoadFailed
                            ? Icons.refresh_rounded
                            : Icons.play_circle_outline_rounded,
                      ),
                label: Text(buttonLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
              ),
            ),
            if (kDebugMode && _adLoadFailed) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isClaiming ? null : _grantCredit,
                child: Text(
                  l10n.adFallbackCompleteButton,
                  style: TextStyle(color: colors.accent),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextButton(
              onPressed: _isClaiming
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(
                l10n.cancelButton,
                style: TextStyle(color: colors.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
