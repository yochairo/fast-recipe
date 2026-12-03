import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/cocinaya_logo.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../widgets/profile_preferences_form.dart';

class CompleteProfilePage extends ConsumerWidget {
  const CompleteProfilePage({super.key, required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.completeProfileTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const CocinayaLogo(
                      variant: CocinayaLogoVariant.mark,
                      height: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.completeProfileIntro,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.35,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ProfilePreferencesForm(
                initialProfile: user,
                isOnboarding: true,
                onSave: (updatedProfile) async {
                  await ref
                      .read(authNotifierProvider.notifier)
                      .updateProfile(updatedProfile);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
