import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/recipe_rating.dart';
import '../providers/recipe_ratings_providers.dart';

Future<void> saveRecipeAndPromptRating(
  BuildContext context,
  WidgetRef ref, {
  required String recipeId,
}) async {
  final l10n = ref.read(l10nProvider);
  final existingList =
      ref.read(savedRecipeRatingsProvider).valueOrNull ??
      const <RecipeRating>[];

  RecipeRating? entry;
  for (final item in existingList) {
    if (item.recipeId == recipeId) {
      entry = item;
      break;
    }
  }

  if (entry == null) {
    try {
      entry = await ref
          .read(savedRecipeRatingsProvider.notifier)
          .saveRecipe(recipeId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.recipeSavedSuccess)));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    }
  }

  if (!context.mounted) return;
  await showRateRecipeSheet(context, ratingEntry: entry);
}

Future<void> showRateRecipeSheet(
  BuildContext context, {
  required RecipeRating ratingEntry,
}) {
  final colors = context.appColors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _RateRecipeSheet(ratingEntry: ratingEntry),
  );
}

class _RateRecipeSheet extends ConsumerStatefulWidget {
  const _RateRecipeSheet({required this.ratingEntry});

  final RecipeRating ratingEntry;

  @override
  ConsumerState<_RateRecipeSheet> createState() => _RateRecipeSheetState();
}

class _RateRecipeSheetState extends ConsumerState<_RateRecipeSheet> {
  late int _selectedRating;
  late final TextEditingController _commentController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.ratingEntry.rating ?? 0;
    _commentController = TextEditingController(
      text: widget.ratingEntry.comment ?? '',
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = ref.read(l10nProvider);
    if (_selectedRating < 1 || _selectedRating > 5) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.rateRecipeSelectStars)));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(savedRecipeRatingsProvider.notifier)
          .rateRecipe(
            ratingId: widget.ratingEntry.id,
            rating: _selectedRating,
            comment: _commentController.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.rateRecipeSuccess)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.rateRecipeTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.ratingEntry.recipeTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: colors.secondary),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.rateRecipeStarsLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  final filled = star <= _selectedRating;
                  return IconButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() => _selectedRating = star),
                    icon: Icon(
                      filled ? Icons.star_rounded : Icons.star_border_rounded,
                      size: 36,
                      color: filled ? colors.brandOrange : colors.secondary,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.rateRecipeCommentLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _commentController,
                enabled: !_isSubmitting,
                minLines: 2,
                maxLines: 4,
                style: TextStyle(fontSize: 14, color: colors.text),
                decoration: InputDecoration(
                  hintText: l10n.rateRecipeCommentHint,
                  hintStyle: TextStyle(fontSize: 13, color: colors.secondary),
                  filled: true,
                  fillColor: colors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.accent),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(l10n.cancelButton),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.rateRecipeSubmit),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
