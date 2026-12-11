import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

enum RewardedAdOutcome {
  earned,
  dismissedWithoutReward,
  failedToLoad,
  failedToShow,
}

/// Manages loading and showing a single AdMob [RewardedAd].
class RewardedAdLoader {
  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  bool get isReady => _rewardedAd != null;
  bool get isLoading => _isLoading;

  Future<bool> load(String adUnitId) {
    if (!AdConfig.isSupportedPlatform) {
      return Future.value(false);
    }
    if (_rewardedAd != null) return Future.value(true);

    final completer = Completer<bool>();
    _isLoading = true;

    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _rewardedAd = ad;
          if (!completer.isCompleted) completer.complete(true);
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed to load: ${error.message}');
          _isLoading = false;
          _rewardedAd = null;
          if (!completer.isCompleted) completer.complete(false);
        },
      ),
    );

    return completer.future;
  }

  Future<RewardedAdOutcome> show() {
    final ad = _rewardedAd;
    if (ad == null) {
      return Future.value(RewardedAdOutcome.failedToLoad);
    }
    _rewardedAd = null;

    final completer = Completer<RewardedAdOutcome>();
    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        if (!completer.isCompleted) {
          completer.complete(
            earned
                ? RewardedAdOutcome.earned
                : RewardedAdOutcome.dismissedWithoutReward,
          );
        }
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('RewardedAd failed to show: ${error.message}');
        failedAd.dispose();
        if (!completer.isCompleted) {
          completer.complete(RewardedAdOutcome.failedToShow);
        }
      },
    );

    ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
      },
    );

    return completer.future;
  }

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}
