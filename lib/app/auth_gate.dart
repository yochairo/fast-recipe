import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/locale_provider.dart';
import '../core/theme/theme.dart';
import '../core/widgets/cocinaya_logo.dart';
import '../features/auth/domain/entities/user_profile.dart';
import '../features/auth/presentation/pages/welcome_page.dart';
import '../features/auth/presentation/state/auth_providers.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/profile/presentation/pages/complete_profile_page.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<UserProfile?>>(authNotifierProvider, (prev, next) {
      final prevId = prev?.valueOrNull?.id;
      final user = next.valueOrNull;
      if (user != null && user.id != prevId) {
        final remoteLang = user.language;
        if (remoteLang != null && remoteLang.isNotEmpty) {
          ref.read(localeProvider.notifier).setLocale(Locale(remoteLang));
        }
      }
    });

    final authStateAsync = ref.watch(authNotifierProvider);

    return authStateAsync.when(
      data: (user) {
        if (user == null) {
          return const WelcomePage();
        }
        if (user.needsOnboarding) {
          return CompleteProfilePage(user: user);
        }
        return const HomePage();
      },
      loading: () => Scaffold(
        backgroundColor: context.appColors.background,
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CocinayaLogo(
                variant: CocinayaLogoVariant.stacked,
                height: 112,
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(),
            ],
          ),
        ),
      ),
      error: (_, __) => const WelcomePage(),
    );
  }
}
