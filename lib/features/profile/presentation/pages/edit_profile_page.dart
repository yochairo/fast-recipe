import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../widgets/profile_preferences_form.dart';

class EditProfilePage extends ConsumerWidget {
  const EditProfilePage({super.key});

  static const routeName = '/edit-profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final userAsync = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.editProfile,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Error: $error', style: TextStyle(color: colors.error)),
        ),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('No hay sesión activa.'));
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: ProfilePreferencesForm(
                initialProfile: user,
                isOnboarding: false,
                onSave: (updatedProfile) async {
                  await ref
                      .read(authNotifierProvider.notifier)
                      .updateProfile(updatedProfile);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.profileUpdatedSuccess),
                      backgroundColor: colors.success,
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
