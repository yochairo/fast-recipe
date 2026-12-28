import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/recipe_generation_result.dart';
import '../state/chat_providers.dart';

class RecipeResultView extends ConsumerStatefulWidget {
  const RecipeResultView({
    super.key,
    required this.result,
    required this.onNewRecipe,
    required this.onSaveRecipe,
    required this.onImproveRecipe,
  });

  final RecipeGenerationResult result;
  final VoidCallback onNewRecipe;
  final ValueChanged<GeneratedRecipe> onSaveRecipe;
  final ValueChanged<String> onImproveRecipe;

  @override
  ConsumerState<RecipeResultView> createState() => _RecipeResultViewState();
}

class _RecipeResultViewState extends ConsumerState<RecipeResultView> {
  final TextEditingController _improveController = TextEditingController();
  bool _showImproveInput = false;

  @override
  void dispose() {
    _improveController.dispose();
    super.dispose();
  }

  void _submitImprovement() {
    final prompt = _improveController.text.trim();
    if (prompt.isEmpty) return;
    _improveController.clear();
    setState(() => _showImproveInput = false);
    widget.onImproveRecipe(prompt);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final saveAsync = ref.watch(recipeSaveNotifierProvider);
    final isSaving = saveAsync.isLoading;
    final isSaved = saveAsync.valueOrNull == true;
    final result = widget.result;
    final hasException = result.exceptions.trim().isNotEmpty;
    if (hasException) {
      return _ExceptionResultView(
        exceptions: result.exceptions.trim(),
        notes: result.notes.trim(),
        l10n: l10n,
        onNewRecipe: widget.onNewRecipe,
      );
    }

    final recipe = result.recipe;
    final canImprove = result.remainingTurns > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Session info bar ───────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 18, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.turnInfo(result.turnCount, result.remainingTurns),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Detected ingredients ──────────────────────────────
          if (result.detectedIngredients.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l10n.detectedIngredientsLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: result.detectedIngredients.map((ingredient) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    ingredient,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.accent,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          if (recipe != null) ...[
            const SizedBox(height: 20),
            _RecipeCard(recipe: recipe),
          ],

          // ── Notes / Exceptions ────────────────────────────────
          if (result.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: colors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.notes,
                      style: TextStyle(fontSize: 13, color: colors.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (result.exceptions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                result.exceptions,
                style: TextStyle(fontSize: 13, color: colors.error),
              ),
            ),
          ],

          const SizedBox(height: 20),
          if (_showImproveInput)
            _ImprovePromptCard(
              controller: _improveController,
              l10n: l10n,
              onCancel: () {
                _improveController.clear();
                setState(() => _showImproveInput = false);
              },
              onSubmit: _submitImprovement,
            )
          else
            _ResultActions(
              l10n: l10n,
              hasRecipe: recipe != null,
              isSaving: isSaving,
              isSaved: isSaved,
              canImprove: canImprove,
              onSave: recipe == null ? null : () => widget.onSaveRecipe(recipe),
              onImprove: canImprove
                  ? () => setState(() => _showImproveInput = true)
                  : null,
              onNewRecipe: widget.onNewRecipe,
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ── Recipe card widget ─────────────────────────────────────────────────

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe});

  final GeneratedRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.text,
                  ),
                ),
                if (recipe.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    recipe.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: colors.secondary,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _MetaChip(
                      icon: Icons.schedule_rounded,
                      label:
                          '${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min',
                    ),
                    _MetaChip(
                      icon: Icons.restaurant_rounded,
                      label: '${recipe.servings} pax',
                    ),
                    _MetaChip(
                      icon: Icons.trending_up_rounded,
                      label: recipe.difficulty,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Ingredients ───────────────────────────────────────
          if (recipe.ingredients.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 18,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ingredientes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...recipe.ingredients.map((ing) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colors.text,
                                  height: 1.35,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${ing.amount} ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(text: ing.name),
                                  if (ing.notes != null &&
                                      ing.notes!.isNotEmpty) ...[
                                    TextSpan(
                                      text: ' (${ing.notes})',
                                      style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                        color: colors.secondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          // ── Instructions ──────────────────────────────────────
          if (recipe.instructions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_list_numbered_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Instrucciones',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...recipe.instructions.asMap().entries.map((entry) {
                    final step = entry.key + 1;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$step',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: colors.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          // ── Tips ──────────────────────────────────────────────
          if (recipe.tips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 18,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Tips',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...recipe.tips.map((tip) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '💡 ',
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.accent,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                tip,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.35,
                                  color: colors.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: 18),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.secondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultActions extends StatelessWidget {
  const _ResultActions({
    required this.l10n,
    required this.hasRecipe,
    required this.isSaving,
    required this.isSaved,
    required this.canImprove,
    required this.onSave,
    required this.onImprove,
    required this.onNewRecipe,
  });

  final AppLocalizations l10n;
  final bool hasRecipe;
  final bool isSaving;
  final bool isSaved;
  final bool canImprove;
  final VoidCallback? onSave;
  final VoidCallback? onImprove;
  final VoidCallback onNewRecipe;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasRecipe)
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: (isSaving || isSaved) ? null : onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      isSaved
                          ? Icons.bookmark_added_rounded
                          : Icons.bookmark_add_outlined,
                    ),
              label: Text(
                isSaving
                    ? l10n.savingRecipeButton
                    : (isSaved
                          ? l10n.recipeSavedButton
                          : l10n.saveRecipeButton),
              ),
            ),
          ),
        if (hasRecipe) const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: onImprove,
            icon: const Icon(Icons.auto_fix_high_rounded),
            label: Text(l10n.improveRecipeButton),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              side: BorderSide(
                color: canImprove ? colors.primary : colors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
        if (!canImprove) ...[
          const SizedBox(height: 6),
          Text(
            l10n.noTurnsLeft,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: colors.secondary),
          ),
        ],
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onNewRecipe,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(l10n.newRecipeButton),
        ),
      ],
    );
  }
}

class _ImprovePromptCard extends StatelessWidget {
  const _ImprovePromptCard({
    required this.controller,
    required this.l10n,
    required this.onCancel,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final AppLocalizations l10n;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.improveRecipeButton,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            maxLength: RecipeInputLimits.maxImprovePromptLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            autofocus: true,
            style: TextStyle(fontSize: 14, color: colors.text),
            decoration: InputDecoration(
              hintText: l10n.improvePromptHint,
              hintStyle: TextStyle(fontSize: 13, color: colors.secondary),
              counterStyle: TextStyle(fontSize: 11, color: colors.secondary),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(l10n.cancelButton),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(l10n.sendImprovementButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExceptionResultView extends StatelessWidget {
  const _ExceptionResultView({
    required this.exceptions,
    required this.notes,
    required this.l10n,
    required this.onNewRecipe,
  });

  final String exceptions;
  final String notes;
  final AppLocalizations l10n;
  final VoidCallback onNewRecipe;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lower = exceptions.toLowerCase();
    final isOffTopic =
        lower.contains('off_topic') ||
        lower.contains('offtopic') ||
        lower.contains('off-topic');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 40,
                  color: colors.error,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isOffTopic ? l10n.offTopicTitle : l10n.exceptionTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isOffTopic ? l10n.offTopicMessage : exceptions,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: colors.secondary,
                ),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          notes,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: colors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onNewRecipe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.newRecipeButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
