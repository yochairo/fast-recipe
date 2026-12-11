import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/recipe_generation_request.dart';
import '../state/chat_providers.dart';

class RecipeGeneratorOptions extends ConsumerWidget {
  const RecipeGeneratorOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final form = ref.watch(recipeGeneratorFormProvider);
    final notifier = ref.read(recipeGeneratorFormProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OptionRow(
          label: l10n.timeLabel,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PrepTimeOption.values.map((option) {
              final isSelected = form.prepTime == option;
              return _PillChip(
                label: _prepTimeLabel(l10n, option),
                isSelected: isSelected,
                onTap: () => notifier.setPrepTime(option),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        _OptionRow(
          label: l10n.mealTypeLabel,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MealTypeOption.values.map((option) {
              final isSelected = form.mealType == option;
              return _PillChip(
                label: _mealTypeLabel(l10n, option),
                isSelected: isSelected,
                onTap: () => notifier.setMealType(option),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        _OptionRow(
          label: l10n.servingsLabel,
          child: Row(
            children: [
              _StepperButton(
                icon: Icons.remove_rounded,
                enabled:
                    form.servings > RecipeGeneratorFormNotifier.minServings,
                onTap: notifier.decrementServings,
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 18,
                      color: colors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.servingsCount(form.servings),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StepperButton(
                icon: Icons.add_rounded,
                enabled:
                    form.servings < RecipeGeneratorFormNotifier.maxServings,
                onTap: notifier.incrementServings,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _prepTimeLabel(AppLocalizations l10n, PrepTimeOption option) {
    return switch (option) {
      PrepTimeOption.under15 => l10n.timeUnder15,
      PrepTimeOption.thirtyMin => l10n.time30Min,
      PrepTimeOption.oneHourPlus => l10n.time1HourPlus,
    };
  }

  String _mealTypeLabel(AppLocalizations l10n, MealTypeOption option) {
    return switch (option) {
      MealTypeOption.breakfast => l10n.mealBreakfast,
      MealTypeOption.lunch => l10n.mealLunch,
      MealTypeOption.dinner => l10n.mealDinner,
      MealTypeOption.drinks => l10n.mealDrinks,
    };
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent : colors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? colors.accent : colors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : colors.text,
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: colors.background,
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? colors.text
              : colors.secondary.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
