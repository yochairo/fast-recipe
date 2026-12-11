import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// AdMob unit IDs for banner and rewarded ads.
///
/// Defaults to Google's official test ad unit IDs so development and testing
/// work out of the box without policy issues. Override via `--dart-define`
/// in `main.dart` for production builds.
class AdConfig {
  const AdConfig({
    this.androidBannerUnitId = _testAndroidBannerUnitId,
    this.iosBannerUnitId = _testIosBannerUnitId,
    this.androidRewardedUnitId = _testAndroidRewardedUnitId,
    this.iosRewardedUnitId = _testIosRewardedUnitId,
  });

  static const String _testAndroidBannerUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testIosBannerUnitId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _testAndroidRewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _testIosRewardedUnitId =
      'ca-app-pub-3940256099942544/1712485313';

  final String androidBannerUnitId;
  final String iosBannerUnitId;
  final String androidRewardedUnitId;
  final String iosRewardedUnitId;

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  String get bannerAdUnitId {
    if (kDebugMode) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? _testIosBannerUnitId
          : _testAndroidBannerUnitId;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? (iosBannerUnitId.isNotEmpty
            ? iosBannerUnitId
            : _testIosBannerUnitId)
        : (androidBannerUnitId.isNotEmpty
            ? androidBannerUnitId
            : _testAndroidBannerUnitId);
  }

  String get rewardedAdUnitId {
    if (kDebugMode) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? _testIosRewardedUnitId
          : _testAndroidRewardedUnitId;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? (iosRewardedUnitId.isNotEmpty
            ? iosRewardedUnitId
            : _testIosRewardedUnitId)
        : (androidRewardedUnitId.isNotEmpty
            ? androidRewardedUnitId
            : _testAndroidRewardedUnitId);
  }
}

final adConfigProvider = Provider<AdConfig>((ref) {
  return const AdConfig();
});
