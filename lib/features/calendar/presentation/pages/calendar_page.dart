import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/theme.dart';
import '../../../recipes/domain/entities/recipe_rating.dart';
import '../../../recipes/presentation/providers/recipe_ratings_providers.dart';
import '../../../recipes/presentation/widgets/rate_recipe_sheet.dart';
import '../../domain/entities/saved_recipe.dart';
import '../state/calendar_providers.dart';
import '../widgets/calendar_month_grid.dart';
import 'saved_recipe_detail_page.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  static DateTime _dayKey(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  String _formatDate(DateTime date, String languageCode) {
    const esMonths = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = (languageCode == 'en' ? enMonths : esMonths)[date.month - 1];
    return '${date.day} $m ${date.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final locale = ref.watch(localeProvider);
    final recipesAsync = ref.watch(calendarRecipesProvider);
    final selectedDay = ref.watch(selectedCalendarDayProvider);
    final focusedMonth = ref.watch(focusedCalendarMonthProvider);

    final allRecipes = recipesAsync.valueOrNull ?? const <SavedRecipe>[];
    final savedRatings =
        ref.watch(savedRecipeRatingsProvider).valueOrNull ??
        const <RecipeRating>[];
    final savedRecipeIds = savedRatings.map((e) => e.recipeId).toSet();
    final daysWithRecipes = allRecipes.map((r) => _dayKey(r.createdAt)).toSet();
    final dayRecipes = allRecipes
        .where((r) => _dayKey(r.createdAt) == selectedDay)
        .toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(l10n.calendarTitle),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(calendarRecipesProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(calendarRecipesProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CalendarMonthGrid(
                focusedMonth: focusedMonth,
                selectedDay: selectedDay,
                daysWithRecipes: daysWithRecipes,
                languageCode: locale.languageCode,
                onSelectDay: (day) => ref
                    .read(selectedCalendarDayProvider.notifier)
                    .selectDay(day),
                onPreviousMonth: () => ref
                    .read(focusedCalendarMonthProvider.notifier)
                    .previousMonth(),
                onNextMonth: () =>
                    ref.read(focusedCalendarMonthProvider.notifier).nextMonth(),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(selectedDay, locale.languageCode),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    l10n.calendarRecipesCount(dayRecipes.length),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (recipesAsync.isLoading && allRecipes.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (recipesAsync.hasError && allRecipes.isEmpty)
                _ErrorState(
                  message: l10n.calendarLoadError,
                  retryLabel: l10n.calendarRetry,
                  onRetry: () =>
                      ref.read(calendarRecipesProvider.notifier).refresh(),
                )
              else if (dayRecipes.isEmpty)
                _EmptyDayState(
                  title: l10n.calendarNoRecipesForDay,
                  subtitle: l10n.calendarNoRecipesHint,
                )
              else
                ...dayRecipes.map(
                  (recipe) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RecipeDayCard(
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

class _RecipeDayCard extends StatelessWidget {
  const _RecipeDayCard({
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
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
                  if (recipe.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: colors.secondary),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$totalMin min · ${recipe.servings} pax',
                        style: TextStyle(fontSize: 12, color: colors.secondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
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

class _EmptyDayState extends StatelessWidget {
  const _EmptyDayState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_note_outlined,
            size: 36,
            color: colors.secondary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.secondary),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, size: 34, color: colors.error),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: colors.text),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
