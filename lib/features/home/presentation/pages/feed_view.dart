import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/cocinaya_logo.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../calendar/domain/entities/saved_recipe.dart';
import '../../../calendar/presentation/pages/saved_recipe_detail_page.dart';
import '../../../calendar/presentation/state/calendar_providers.dart';
import '../../../chat/domain/entities/recipe_generation_request.dart';
import '../../../chat/presentation/state/chat_providers.dart';
import '../../../recipes/domain/entities/recipe_rating.dart';
import '../../../recipes/presentation/providers/recipe_ratings_providers.dart';
import '../../../recipes/presentation/widgets/rate_recipe_sheet.dart';

class FeedView extends ConsumerStatefulWidget {
  const FeedView({super.key, required this.onNavigateToTab});

  final ValueChanged<int> onNavigateToTab;

  @override
  ConsumerState<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends ConsumerState<FeedView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openGeneratorWithPreset({
    PrepTimeOption? prepTime,
    ChefStyleOption? chefStyle,
    MealTypeOption? mealType,
  }) {
    final formNotifier = ref.read(recipeGeneratorFormProvider.notifier);
    if (prepTime != null) formNotifier.setPrepTime(prepTime);
    if (chefStyle != null) formNotifier.setChefStyle(chefStyle);
    if (mealType != null) formNotifier.setMealType(mealType);
    widget.onNavigateToTab(2);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final currentUser = ref.watch(authNotifierProvider).valueOrNull;
    final recipesAsync = ref.watch(calendarRecipesProvider);
    final allRecipes = recipesAsync.valueOrNull ?? const <SavedRecipe>[];
    final savedRatings =
        ref.watch(savedRecipeRatingsProvider).valueOrNull ??
        const <RecipeRating>[];
    final savedRecipeIds = savedRatings.map((e) => e.recipeId).toSet();

    final filteredRecipes = _query.isEmpty
        ? allRecipes.take(5).toList()
        : allRecipes
              .where(
                (r) =>
                    r.title.toLowerCase().contains(_query) ||
                    r.description.toLowerCase().contains(_query),
              )
              .take(5)
              .toList();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(calendarRecipesProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _GreetingHeader(
                name: currentUser?.displayName ?? 'Chef',
                l10n: l10n,
              ),
              const SizedBox(height: 16),
              _SearchField(
                controller: _searchController,
                hint: l10n.searchRecipesHint,
                hasText: _query.isNotEmpty,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              const SizedBox(height: 20),
              _HeroGeneratorCard(
                l10n: l10n,
                onTap: () => widget.onNavigateToTab(2),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.homeQuickIdeas,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 12),
              _QuickIdeasStrip(
                l10n: l10n,
                onPresetSelected: _openGeneratorWithPreset,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.homeRecentRecipes,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateToTab(1),
                    child: Text(l10n.homeSeeCalendar),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (recipesAsync.isLoading && allRecipes.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (filteredRecipes.isEmpty)
                _EmptyRecipesCard(
                  l10n: l10n,
                  onTap: () => widget.onNavigateToTab(2),
                )
              else
                ...filteredRecipes.map(
                  (recipe) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RecentRecipeCard(
                      recipe: recipe,
                      isSaved: savedRecipeIds.contains(recipe.id),
                      saveTooltip: savedRecipeIds.contains(recipe.id)
                          ? l10n.rateButton
                          : l10n.saveButtonShort,
                      onSaveTap: () => saveRecipeAndPromptRating(
                        context,
                        ref,
                        recipeId: recipe.id,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SavedRecipeDetailPage(recipe: recipe),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.name, required this.l10n});

  final String name;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CocinayaLogo(
          variant: CocinayaLogoVariant.horizontal,
          height: 30,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.greeting(name),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.homeSubtitle,
          style: TextStyle(fontSize: 14, color: colors.secondary),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.hasText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(fontSize: 14, color: colors.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: colors.secondary),
        prefixIcon: Icon(Icons.search_rounded, color: colors.secondary),
        suffixIcon: hasText
            ? IconButton(
                onPressed: onClear,
                icon: Icon(Icons.close_rounded, color: colors.secondary),
              )
            : null,
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.accent),
        ),
      ),
    );
  }
}

class _HeroGeneratorCard extends StatelessWidget {
  const _HeroGeneratorCard({required this.l10n, required this.onTap});

  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary,
            Color.lerp(colors.brandGreen, const Color(0xFF1E5438), 0.5)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.brandGreen.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const CocinayaLogo(
                  variant: CocinayaLogoVariant.mark,
                  height: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.homeHeroTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.homeHeroSubtitle,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.highlight,
              foregroundColor: AppColors.brandEspresso,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            icon: const Icon(Icons.restaurant_menu_rounded, size: 18),
            label: Text(
              l10n.homeHeroCta,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickIdeasStrip extends StatelessWidget {
  const _QuickIdeasStrip({required this.l10n, required this.onPresetSelected});

  final AppLocalizations l10n;
  final void Function({
    PrepTimeOption? prepTime,
    ChefStyleOption? chefStyle,
    MealTypeOption? mealType,
  })
  onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.bolt_rounded,
        label: l10n.timeUnder15,
        onTap: () => onPresetSelected(
          prepTime: PrepTimeOption.under15,
          chefStyle: ChefStyleOption.quick,
        ),
      ),
      (
        icon: Icons.eco_outlined,
        label: l10n.chefHealthy,
        onTap: () => onPresetSelected(chefStyle: ChefStyleOption.healthy),
      ),
      (
        icon: Icons.free_breakfast_outlined,
        label: l10n.mealBreakfast,
        onTap: () => onPresetSelected(mealType: MealTypeOption.breakfast),
      ),
      (
        icon: Icons.lunch_dining_outlined,
        label: l10n.mealLunch,
        onTap: () => onPresetSelected(mealType: MealTypeOption.lunch),
      ),
      (
        icon: Icons.nights_stay_outlined,
        label: l10n.mealDinner,
        onTap: () => onPresetSelected(mealType: MealTypeOption.dinner),
      ),
    ];

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return _QuickIdeaCard(
            icon: item.icon,
            label: item.label,
            onTap: item.onTap,
          );
        },
      ),
    );
  }
}

class _QuickIdeaCard extends StatelessWidget {
  const _QuickIdeaCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 104,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: colors.accent, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentRecipeCard extends StatelessWidget {
  const _RecentRecipeCard({
    required this.recipe,
    required this.isSaved,
    required this.saveTooltip,
    required this.onSaveTap,
    required this.onTap,
  });

  final SavedRecipe recipe;
  final bool isSaved;
  final String saveTooltip;
  final VoidCallback onSaveTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final totalMin = recipe.prepTimeMinutes + recipe.cookTimeMinutes;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.restaurant_menu_rounded,
                color: colors.accent,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalMin min · ${recipe.servings} pax',
                    style: TextStyle(fontSize: 12, color: colors.secondary),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onSaveTap,
              tooltip: saveTooltip,
              icon: Icon(
                isSaved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isSaved ? colors.accent : colors.secondary,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.secondary),
          ],
        ),
      ),
    );
  }
}

class _EmptyRecipesCard extends StatelessWidget {
  const _EmptyRecipesCard({required this.l10n, required this.onTap});

  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          children: [
            Icon(
              Icons.menu_book_rounded,
              size: 34,
              color: colors.accent.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.homeEmptyRecipesTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.homeEmptyRecipesSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.secondary),
            ),
          ],
        ),
      ),
    );
  }
}
