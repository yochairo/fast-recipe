import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../calendar/domain/entities/saved_recipe.dart';
import '../../../calendar/presentation/pages/saved_recipe_detail_page.dart';
import '../../../recipes/domain/entities/recipe_rating.dart';
import '../../../recipes/presentation/providers/recipe_ratings_providers.dart';
import '../../../recipes/presentation/widgets/rate_recipe_sheet.dart';
import 'edit_profile_page.dart';
import 'settings_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final currentUserAsync = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.myProfile,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: l10n.moreOptions,
            onPressed: () => _showProfileMenu(context, ref),
          ),
        ],
      ),
      body: currentUserAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Error: $error', style: TextStyle(color: colors.error)),
        ),
        data: (user) {
          final savedRatingsAsync = ref.watch(savedRecipeRatingsProvider);
          final savedRatings =
              savedRatingsAsync.valueOrNull ?? const <RecipeRating>[];

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(savedRecipeRatingsProvider.notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 12.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileHeader(user: user, l10n: l10n),
                  const SizedBox(height: 24),
                  _PreferencesSummaryCard(user: user, l10n: l10n),
                  const SizedBox(height: 28),
                  Text(
                    l10n.savedRecipesTitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (savedRatingsAsync.isLoading && savedRatings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (savedRatingsAsync.hasError && savedRatings.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.calendarLoadError,
                                style: TextStyle(color: colors.secondary),
                              ),
                            ),
                            TextButton(
                              onPressed: () => ref
                                  .read(savedRecipeRatingsProvider.notifier)
                                  .refresh(),
                              child: Text(l10n.calendarRetry),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (savedRatings.isEmpty)
                    _EmptyFavoritesCard(l10n: l10n)
                  else
                    ...savedRatings.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SavedRecipeRatingCard(
                          entry: entry,
                          l10n: l10n,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SavedRecipeDetailPage(
                                recipe: _toSavedRecipe(entry),
                              ),
                            ),
                          ),
                          onRateTap: () =>
                              showRateRecipeSheet(context, ratingEntry: entry),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  SavedRecipe _toSavedRecipe(RecipeRating entry) {
    return SavedRecipe(
      id: entry.recipeId,
      userId: entry.userId,
      title: entry.recipeTitle,
      description: entry.recipeDescription,
      difficulty: entry.difficulty,
      prepTimeMinutes: entry.prepTimeMinutes,
      cookTimeMinutes: entry.cookTimeMinutes,
      servings: entry.servings,
      ingredients: entry.ingredients
          .map(
            (i) => SavedRecipeIngredient(
              name: i.name,
              amount: i.amount,
              notes: i.notes,
            ),
          )
          .toList(),
      instructions: entry.instructions,
      tips: entry.tips,
      recipeLanguage: entry.recipeLanguage,
      createdAt: entry.recipeCreatedAt,
    );
  }

  void _showProfileMenu(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.read(l10nProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Barra superior de arrastre
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Icon(Icons.settings_outlined, color: colors.text),
                  title: Text(
                    l10n.settings,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    Navigator.pushNamed(context, SettingsPage.routeName);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.logout_rounded, color: colors.accent),
                  title: Text(
                    l10n.signOut,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: colors.accent,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    ref.read(authNotifierProvider.notifier).signOut();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user, required this.l10n});

  final UserProfile? user;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final displayName = user?.displayName ?? 'Invitado';
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'I';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar con botón de cámara superpuesto
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: colors.primary,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: colors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.surface, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            // Información del usuario
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 15, color: colors.accent),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          l10n.locationUndefined,
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.text,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.discoveringRecipes,
                    style: TextStyle(fontSize: 12, color: colors.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Botón Editar perfil
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, EditProfilePage.routeName);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.accent,
              side: BorderSide(color: colors.accent, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.edit, size: 15),
            label: Text(
              l10n.editProfile,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreferencesSummaryCard extends StatelessWidget {
  const _PreferencesSummaryCard({required this.user, required this.l10n});

  final UserProfile? user;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final prefs = user?.parsedPreferences;

    if (prefs == null) return const SizedBox.shrink();

    final cuisines = prefs.favoriteCuisines.isEmpty
        ? l10n.unspecified
        : l10n.translateOptions(prefs.favoriteCuisines).join(', ');
    final allergies = prefs.allergies.isEmpty
        ? l10n.none
        : l10n.translateOptions(prefs.allergies).join(', ');
    final diet = l10n.translateOption(prefs.dietType ?? 'Sin restricciones');
    final level = l10n.translateOption(prefs.cookingLevel ?? 'Intermedio');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.myPreferences,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 12),
            _PreferenceRow(
              icon: Icons.restaurant_outlined,
              label: l10n.favoriteFood,
              value: cuisines,
            ),
            const SizedBox(height: 8),
            _PreferenceRow(
              icon: Icons.health_and_safety_outlined,
              label: l10n.allergies,
              value: allergies,
            ),
            const SizedBox(height: 8),
            _PreferenceRow(
              icon: Icons.eco_outlined,
              label: l10n.diet,
              value: diet,
            ),
            const SizedBox(height: 8),
            _PreferenceRow(
              icon: Icons.soup_kitchen_outlined,
              label: l10n.cookingLevel,
              value: level,
            ),
            const SizedBox(height: 8),
            _PreferenceRow(
              icon: Icons.language_outlined,
              label: l10n.language,
              value: AppLanguages.fromCode(user?.language).nativeName,
            ),
            if (prefs.dislikedIngredients.isNotEmpty) ...[
              const SizedBox(height: 8),
              _PreferenceRow(
                icon: Icons.no_food_outlined,
                label: l10n.avoid,
                value: l10n
                    .translateIngredients(prefs.dislikedIngredients)
                    .join(', '),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 13.5, color: colors.text),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(color: colors.secondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SavedRecipeRatingCard extends StatelessWidget {
  const _SavedRecipeRatingCard({
    required this.entry,
    required this.l10n,
    required this.onTap,
    required this.onRateTap,
  });

  final RecipeRating entry;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback onRateTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final totalMin = entry.prepTimeMinutes + entry.cookTimeMinutes;
    final rating = entry.rating;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    color: colors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.recipeTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$totalMin min · ${entry.servings} pax',
                        style: TextStyle(fontSize: 12, color: colors.secondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colors.secondary),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (rating != null) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (index) {
                      final filled = index + 1 <= rating;
                      return Icon(
                        filled ? Icons.star_rounded : Icons.star_border_rounded,
                        size: 18,
                        color: filled ? colors.brandOrange : colors.secondary,
                      );
                    }),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.unratedBadge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: onRateTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.accent,
                    side: BorderSide(color: colors.accent, width: 1.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    rating != null
                        ? Icons.edit_outlined
                        : Icons.star_outline_rounded,
                    size: 16,
                  ),
                  label: Text(
                    rating != null ? l10n.editRatingButton : l10n.rateButton,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (entry.comment != null && entry.comment!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                entry.comment!,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.secondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyFavoritesCard extends StatelessWidget {
  const _EmptyFavoritesCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.bookmark_border_rounded,
                size: 38,
                color: colors.secondary,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.noFollowedRecipesTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.noFollowedRecipesSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: colors.secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
