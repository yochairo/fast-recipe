import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/ads/ad_config.dart';
import 'core/theme/theme.dart';
import 'features/auth/presentation/state/auth_providers.dart';
import 'features/chat/presentation/state/chat_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();

  final rawUrl = const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://placeholder.supabase.co',
  ).trim();

  // Asegura que la URL base de Supabase sea el host origen (sin sufijos como /rest/v1/)
  final parsedUri = Uri.tryParse(rawUrl);
  final supabaseUrl =
      parsedUri != null && parsedUri.hasScheme && parsedUri.host.isNotEmpty
      ? '${parsedUri.scheme}://${parsedUri.host}${parsedUri.hasPort ? ':${parsedUri.port}' : ''}'
      : rawUrl;
  const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: 'placeholder-anon-key',
    ),
  );

  const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://fast-recipe-back.onrender.com/api/v1',
  );

  const adConfig = AdConfig(
    androidBannerUnitId: String.fromEnvironment('ADMOB_BANNER_UNIT_ID_ANDROID'),
    iosBannerUnitId: String.fromEnvironment('ADMOB_BANNER_UNIT_ID_IOS'),
    androidRewardedUnitId: String.fromEnvironment(
      'ADMOB_REWARDED_UNIT_ID_ANDROID',
    ),
    iosRewardedUnitId: String.fromEnvironment('ADMOB_REWARDED_UNIT_ID_IOS'),
  );

  const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  if (AdConfig.isSupportedPlatform) {
    unawaited(
      MobileAds.instance.initialize().catchError((Object error) {
        debugPrint('MobileAds init error: $error');
        return InitializationStatus(<String, AdapterStatus>{});
      }),
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        apiBaseUrlProvider.overrideWithValue(apiBaseUrl.trim()),
        adConfigProvider.overrideWithValue(adConfig),
        googleWebClientIdProvider.overrideWithValue(googleWebClientId.trim()),
        googleIosClientIdProvider.overrideWithValue(googleIosClientId.trim()),
      ],
      child: const FastRecipeApp(),
    ),
  );
}
