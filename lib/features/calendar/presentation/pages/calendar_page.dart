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
import '../widgets/calendar_week_strip.dart';
import 'saved_recipe_detail_page.dart';

enum _RecipeFilter { all, favorites }

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _RecipeFilter _filter = _RecipeFilter.all;
  bool _isCalendarExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
  Widget build(BuildContext context) {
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
    final ratingsByRecipeId = {for (final r in savedRatings) r.recipeId: r};
    final savedRecipeIds = ratingsByRecipeId.keys.toSet();
    final daysWithRecipes = allRecipes.map((r) => _dayKey(r.createdAt)).toSet();
    final isSearching = _query.isNotEmpty;
    final showCalendar = _filter == _RecipeFilter.all && !isSearching;
    final baseRecipes = _filter == _RecipeFilter.favorites
        ? allRecipes.where((r) => savedRecipeIds.contains(r.id))
        : allRecipes;
    final displayedRecipes = showCalendar
        ? baseRecipes.where((r) => _dayKey(r.createdAt) == selectedDay).toList()
        : baseRecipes
              .where(
                (r) =>
                    !isSearching ||
                    r.title.toLowerCase().contains(_query) ||
                    r.description.toLowerCase().contains(_query),
              )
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
              _SearchField(
                controller: _searchController,
                hint: l10n.searchRecipesHint,
                hasText: isSearching,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              const SizedBox(height: 12),
              _FilterChipsRow(
                selected: _filter,
                allLabel: l10n.filterAll,
                favoritesLabel: l10n.filterFavorites,
                showCalendarToggle: showCalendar,
                isCalendarExpanded: _isCalendarExpanded,
                expandLabel: l10n.calendarExpandMonth,
                collapseLabel: l10n.calendarCollapseWeek,
                onSelected: (value) => setState(() => _filter = value),
                onToggleCalendar: () =>
                    setState(() => _isCalendarExpanded = !_isCalendarExpanded),
              ),
              const SizedBox(height: 16),
              if (showCalendar) ...[
                if (_isCalendarExpanded)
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
                    onNextMonth: () => ref
                        .read(focusedCalendarMonthProvider.notifier)
                        .nextMonth(),
                  )
                else
                  CalendarWeekStrip(
                    selectedDay: selectedDay,
                    daysWithRecipes: daysWithRecipes,
                    languageCode: locale.languageCode,
                    onSelectDay: (day) => ref
                        .read(selectedCalendarDayProvider.notifier)
                        .selectDay(day),
                    onPreviousWeek: () => ref
                        .read(selectedCalendarDayProvider.notifier)
                        .selectDay(
                          DateTime(
                            selectedDay.year,
                            selectedDay.month,
                            selectedDay.day - 7,
                          ),
                        ),
                    onNextWeek: () => ref
                        .read(selectedCalendarDayProvider.notifier)
                        .selectDay(
                          DateTime(
                            selectedDay.year,
                            selectedDay.month,
                            selectedDay.day + 7,
                          ),
                        ),
                  ),
                const SizedBox(height: 18),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    showCalendar
                        ? _formatDate(selectedDay, locale.languageCode)
                        : (_filter == _RecipeFilter.favorites
                              ? l10n.filterFavorites
                              : l10n.filterAll),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    l10n.calendarRecipesCount(displayedRecipes.length),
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
              else if (displayedRecipes.isEmpty)
                _EmptyDayState(
                  title: isSearching
                      ? l10n.noSearchResultsTitle
                      : (_filter == _RecipeFilter.favorites
                            ? l10n.noFavoriteRecipesTitle
                            : l10n.calendarNoRecipesForDay),
                  subtitle: isSearching
                      ? l10n.noSearchResultsHint
                      : (_filter == _RecipeFilter.favorites
                            ? l10n.noFavoriteRecipesHint
                            : l10n.calendarNoRecipesHint),
                )
              else
                ...displayedRecipes.map((recipe) {
                  final ratingEntry = ratingsByRecipeId[recipe.id];
                  final isSaved = ratingEntry != null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RecipeDayCard(
                      recipe: recipe,
                      l10n: l10n,
                      isSaved: isSaved,
                      ratingEntry: ratingEntry,
                      showRatingSection: _filter == _RecipeFilter.favorites,
                      saveTooltip: isSaved
                          ? l10n.rateButton
                          : l10n.saveButtonShort,
                      onSaveTap: () => saveRecipeAndPromptRating(
                        context,
                        ref,
                        recipeId: recipe.id,
                      ),
                      onRateTap: ratingEntry == null
                          ? null
                          : () => showRateRecipeSheet(
                              context,
                              ratingEntry: ratingEntry,
                            ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SavedRecipeDetailPage(recipe: recipe),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({
    required this.selected,
    required this.allLabel,
    required this.favoritesLabel,
    required this.showCalendarToggle,
    required this.isCalendarExpanded,
    required this.expandLabel,
    required this.collapseLabel,
    required this.onSelected,
    required this.onToggleCalendar,
  });

  final _RecipeFilter selected;
  final String allLabel;
  final String favoritesLabel;
  final bool showCalendarToggle;
  final bool isCalendarExpanded;
  final String expandLabel;
  final String collapseLabel;
  final ValueChanged<_RecipeFilter> onSelected;
  final VoidCallback onToggleCalendar;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        ChoiceChip(
          label: Text(allLabel),
          selected: selected == _RecipeFilter.all,
          onSelected: (_) => onSelected(_RecipeFilter.all),
          selectedColor: colors.accent.withValues(alpha: 0.16),
          labelStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected == _RecipeFilter.all ? colors.accent : colors.text,
          ),
          side: BorderSide(
            color: selected == _RecipeFilter.all
                ? colors.accent
                : colors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          showCheckmark: false,
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: Text(favoritesLabel),
          selected: selected == _RecipeFilter.favorites,
          onSelected: (_) => onSelected(_RecipeFilter.favorites),
          selectedColor: colors.accent.withValues(alpha: 0.16),
          labelStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected == _RecipeFilter.favorites
                ? colors.accent
                : colors.text,
          ),
          side: BorderSide(
            color: selected == _RecipeFilter.favorites
                ? colors.accent
                : colors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          showCheckmark: false,
        ),
        if (showCalendarToggle) ...[
          const Spacer(),
          TextButton.icon(
            onPressed: onToggleCalendar,
            style: TextButton.styleFrom(
              foregroundColor: colors.accent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
            icon: Icon(
              isCalendarExpanded
                  ? Icons.view_week_outlined
                  : Icons.calendar_month_outlined,
              size: 18,
            ),
            label: Text(
              isCalendarExpanded ? collapseLabel : expandLabel,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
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

class _RecipeDayCard extends StatelessWidget {
  const _RecipeDayCard({
    required this.recipe,
    required this.l10n,
    required this.isSaved,
    required this.saveTooltip,
    required this.onSaveTap,
    required this.onTap,
    this.ratingEntry,
    this.showRatingSection = false,
    this.onRateTap,
  });

  final SavedRecipe recipe;
  final AppLocalizations l10n;
  final bool isSaved;
  final String saveTooltip;
  final VoidCallback onSaveTap;
  final VoidCallback onTap;
  final RecipeRating? ratingEntry;
  final bool showRatingSection;
  final VoidCallback? onRateTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final totalMin = recipe.prepTimeMinutes + recipe.cookTimeMinutes;
    final rating = ratingEntry?.rating;
    final comment = ratingEntry?.comment;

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
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.secondary,
                          ),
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
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.secondary,
                            ),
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
            if (showRatingSection && ratingEntry != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (rating != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final filled = index + 1 <= rating;
                        return Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 18,
                          color: filled ? colors.brandOrange : colors.secondary,
                        );
                      }),
                    )
                  else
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
              if (comment != null && comment.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  comment,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.secondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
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
