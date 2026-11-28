import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/presentation/state/auth_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        children: [
          Text(
            l10n.appPreferences,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: colors.secondary,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: colors.primary,
                  ),
                  title: Text(l10n.notifications),
                  subtitle: Text(l10n.notificationsSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),
                _LanguageListTile(colors: colors, l10n: l10n),
                const Divider(height: 1),
                _ThemeListTile(colors: colors, l10n: l10n),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.accountAndPrivacy,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: colors.secondary,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.lock_outline, color: colors.primary),
                  title: Text(l10n.security),
                  subtitle: Text(l10n.securitySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.description_outlined,
                    color: colors.primary,
                  ),
                  title: Text(l10n.termsAndConditions),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ref.read(authNotifierProvider.notifier).signOut();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageListTile extends ConsumerWidget {
  const _LanguageListTile({required this.colors, required this.l10n});

  final AppColorsExtension colors;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final currentLanguage = AppLanguages.fromCode(currentLocale.languageCode);

    return ListTile(
      leading: Icon(Icons.language_outlined, color: colors.primary),
      title: Text(l10n.language),
      subtitle: Text(currentLanguage.nativeName),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showLanguageDialog(context, ref, currentLocale),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) {
    final colors = context.appColors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    l10n.selectLanguage,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...AppLanguages.supported.map((lang) {
                  final isSelected = lang.code == currentLocale.languageCode;
                  return ListTile(
                    leading: Icon(
                      Icons.translate_rounded,
                      color: isSelected ? colors.primary : colors.secondary,
                    ),
                    title: Text(
                      lang.nativeName,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: colors.text,
                      ),
                    ),
                    subtitle: Text(
                      lang.name,
                      style: TextStyle(fontSize: 12, color: colors.secondary),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: colors.primary,
                          )
                        : Icon(Icons.circle_outlined, color: colors.border),
                    onTap: () {
                      ref.read(localeProvider.notifier).setLocale(lang.locale);
                      final currentUser = ref
                          .read(authNotifierProvider)
                          .valueOrNull;
                      if (currentUser != null &&
                          currentUser.language != lang.code) {
                        ref
                            .read(authNotifierProvider.notifier)
                            .updateProfile(
                              currentUser.copyWith(language: lang.code),
                            )
                            .ignore();
                      }
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemeListTile extends ConsumerWidget {
  const _ThemeListTile({required this.colors, required this.l10n});

  final AppColorsExtension colors;
  final AppLocalizations l10n;

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return l10n.themeLight;
      case ThemeMode.dark:
        return l10n.themeDark;
      case ThemeMode.system:
        return l10n.themeSystem;
    }
  }

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(themeModeProvider);

    return ListTile(
      leading: Icon(_themeIcon(currentMode), color: colors.primary),
      title: Text(l10n.theme),
      subtitle: Text(_themeLabel(currentMode)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showThemeDialog(context, ref, currentMode),
    );
  }

  void _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentMode,
  ) {
    final colors = context.appColors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    l10n.selectTheme,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ThemeOption(
                  icon: Icons.brightness_auto_outlined,
                  label: l10n.themeSystem,
                  subtitle: l10n.themeSystemSubtitle,
                  isSelected: currentMode == ThemeMode.system,
                  onTap: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.system);
                    Navigator.pop(sheetContext);
                  },
                ),
                _ThemeOption(
                  icon: Icons.light_mode_outlined,
                  label: l10n.themeLight,
                  subtitle: l10n.themeLightSubtitle,
                  isSelected: currentMode == ThemeMode.light,
                  onTap: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.light);
                    Navigator.pop(sheetContext);
                  },
                ),
                _ThemeOption(
                  icon: Icons.dark_mode_outlined,
                  label: l10n.themeDark,
                  subtitle: l10n.themeDarkSubtitle,
                  isSelected: currentMode == ThemeMode.dark,
                  onTap: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.dark);
                    Navigator.pop(sheetContext);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? colors.primary : colors.secondary,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: colors.text,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: colors.secondary),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle_rounded, color: colors.primary)
          : Icon(Icons.circle_outlined, color: colors.border),
      onTap: onTap,
    );
  }
}
