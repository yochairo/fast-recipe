import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/domain/entities/user_preferences.dart';
import '../../../auth/domain/entities/user_profile.dart';

class ProfilePreferencesForm extends ConsumerStatefulWidget {
  const ProfilePreferencesForm({
    super.key,
    required this.initialProfile,
    required this.isOnboarding,
    required this.onSave,
  });

  final UserProfile initialProfile;
  final bool isOnboarding;
  final Future<void> Function(UserProfile updatedProfile) onSave;

  @override
  ConsumerState<ProfilePreferencesForm> createState() =>
      _ProfilePreferencesFormState();
}

class _ProfilePreferencesFormState
    extends ConsumerState<ProfilePreferencesForm> {
  static const _cuisineOptions = [
    'Mexicana',
    'Italiana',
    'Asiática',
    'Mediterránea',
    'Española',
    'Rápida',
    'Tradicional de mi región',
  ];

  static const _allergyOptions = [
    'Ninguna',
    'Gluten',
    'Lácteos',
    'Huevo',
    'Frutos secos',
    'Maní',
    'Soja',
    'Mariscos',
    'Pescado',
    'Crustáceos',
    'Mostaza',
  ];

  static const _dietOptions = [
    'Sin restricciones',
    'Vegetariana',
    'Vegana',
    'Pescetariana',
    'Keto',
  ];

  static const _cookingLevelOptions = [
    'Principiante',
    'Intermedio',
    'Avanzado',
  ];

  static const _ingredientCatalog = [
    'Aceitunas',
    'Aguacate',
    'Ají / Picante',
    'Ajo',
    'Alcachofa',
    'Alcohol',
    'Almendras',
    'Apio',
    'Atún',
    'Azúcar añadida',
    'Berenjena',
    'Brócoli',
    'Café',
    'Calabacín',
    'Camarones',
    'Canela',
    'Cebolla',
    'Cerdo',
    'Champiñones',
    'Chocolate',
    'Cilantro',
    'Coco',
    'Coliflor',
    'Comino',
    'Cordero',
    'Crema de leche',
    'Espinaca',
    'Frijoles',
    'Frutos secos',
    'Garbanzos',
    'Gluten',
    'Huevo',
    'Jengibre',
    'Lácteos',
    'Leche',
    'Lentejas',
    'Maíz',
    'Maní',
    'Mantequilla',
    'Mariscos',
    'Mayonesa',
    'Miel',
    'Mostaza',
    'Nueces',
    'Pasas',
    'Pavo',
    'Pepino',
    'Perejil',
    'Pescado',
    'Pimentón',
    'Pimienta',
    'Piña',
    'Pollo',
    'Queso',
    'Remolacha',
    'Repollo',
    'Res',
    'Salmón',
    'Sésamo',
    'Soja',
    'Tofu',
    'Tomate',
    'Trigo',
    'Vísceras',
    'Yogur',
    'Zanahoria',
  ];

  static const _countryCatalog = [
    'Alemania',
    'Argentina',
    'Australia',
    'Austria',
    'Bélgica',
    'Bolivia',
    'Brasil',
    'Canadá',
    'Chile',
    'China',
    'Colombia',
    'Corea del Sur',
    'Costa Rica',
    'Cuba',
    'Dinamarca',
    'Ecuador',
    'Egipto',
    'El Salvador',
    'Emiratos Árabes Unidos',
    'España',
    'Estados Unidos',
    'Filipinas',
    'Francia',
    'Grecia',
    'Guatemala',
    'Honduras',
    'India',
    'Indonesia',
    'Irlanda',
    'Israel',
    'Italia',
    'Japón',
    'Marruecos',
    'México',
    'Nicaragua',
    'Noruega',
    'Nueva Zelanda',
    'Países Bajos',
    'Panamá',
    'Paraguay',
    'Perú',
    'Polonia',
    'Portugal',
    'Puerto Rico',
    'Reino Unido',
    'República Dominicana',
    'Rusia',
    'Sudáfrica',
    'Suecia',
    'Suiza',
    'Tailandia',
    'Turquía',
    'Uruguay',
    'Venezuela',
    'Vietnam',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;
  late TextEditingController _autocompleteController;
  TextEditingController? _countryController;

  late Set<String> _selectedCuisines;
  late Set<String> _selectedAllergies;
  late String _selectedDiet;
  late String _selectedCookingLevel;
  late List<String> _dislikedIngredients;
  String? _selectedCountry;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final prefs = widget.initialProfile.parsedPreferences;
    _nicknameController = TextEditingController(
      text: widget.initialProfile.nickname ?? '',
    );
    _autocompleteController = TextEditingController();
    _dislikedIngredients = List<String>.from(prefs.dislikedIngredients);
    _selectedCuisines = Set<String>.from(prefs.favoriteCuisines);
    _selectedAllergies = prefs.allergies.isEmpty
        ? {'Ninguna'}
        : Set<String>.from(prefs.allergies);
    _selectedDiet = prefs.dietType ?? 'Sin restricciones';
    _selectedCookingLevel = prefs.cookingLevel ?? 'Intermedio';
    _selectedCountry = prefs.country;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  String _normalize(String text) {
    const accents = 'áéíóúüñÁÉÍÓÚÜÑ';
    const plain = 'aeiouunAEIOUUN';
    var result = text.toLowerCase().trim();
    for (var i = 0; i < accents.length; i++) {
      result = result.replaceAll(accents[i], plain[i]);
    }
    return result;
  }

  void _addCatalogIngredient(String ingredient) {
    final alreadySelected = _dislikedIngredients.any(
      (item) => _normalize(item) == _normalize(ingredient),
    );
    setState(() {
      if (!alreadySelected) {
        _dislikedIngredients.add(ingredient);
      }
      _autocompleteController.clear();
    });
  }

  void _removeDislikedTag(String tag) {
    setState(() {
      _dislikedIngredients.remove(tag);
    });
  }

  void _toggleCuisine(String cuisine) {
    setState(() {
      if (_selectedCuisines.contains(cuisine)) {
        _selectedCuisines.remove(cuisine);
      } else {
        _selectedCuisines.add(cuisine);
      }
    });
  }

  void _toggleAllergy(String allergy) {
    setState(() {
      if (allergy == 'Ninguna') {
        _selectedAllergies
          ..clear()
          ..add('Ninguna');
        return;
      }
      _selectedAllergies.remove('Ninguna');
      if (_selectedAllergies.contains(allergy)) {
        _selectedAllergies.remove(allergy);
      } else {
        _selectedAllergies.add(allergy);
      }
      if (_selectedAllergies.isEmpty) {
        _selectedAllergies.add('Ninguna');
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final disliked = List<String>.from(_dislikedIngredients);

      final allergiesToSave = _selectedAllergies.contains('Ninguna')
          ? <String>[]
          : _selectedAllergies.toList();

      final newPrefs = UserPreferences(
        favoriteCuisines: _selectedCuisines.toList(),
        allergies: allergiesToSave,
        dietType: _selectedDiet,
        cookingLevel: _selectedCookingLevel,
        dislikedIngredients: disliked,
        country: _selectedCountry,
        onboardingCompleted: true,
      );

      final updatedProfile = widget.initialProfile.copyWith(
        nickname: _nicknameController.text.trim(),
        preferences: newPrefs.toMap(),
        language:
            widget.initialProfile.language ??
            ref.read(localeProvider).languageCode,
        timezone: widget.initialProfile.timezone ?? DateTime.now().timeZoneName,
      );

      await widget.onSave(updatedProfile);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: context.appColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionLabel(
            title: l10n.nicknameTitle,
            subtitle: l10n.nicknameSubtitle,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _nicknameController,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.nicknameLabel,
              hintText: 'Ej. ChefAlex',
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) {
                return l10n.nicknameRequiredError;
              }
              if (trimmed.length < 2) {
                return l10n.nicknameMinLengthError;
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          _SectionLabel(
            title: l10n.countryTitle,
            subtitle: l10n.countrySubtitle,
          ),
          const SizedBox(height: 10),
          Autocomplete<String>(
            initialValue: TextEditingValue(text: _selectedCountry ?? ''),
            optionsBuilder: (textEditingValue) {
              final query = _normalize(textEditingValue.text);
              if (query.isEmpty) {
                return _countryCatalog;
              }
              return _countryCatalog.where(
                (country) => _normalize(country).contains(query),
              );
            },
            onSelected: (selection) {
              setState(() => _selectedCountry = selection);
            },
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
                  _countryController = textEditingController;
                  return TextField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      final trimmed = value.trim();
                      if (trimmed.isEmpty && _selectedCountry != null) {
                        setState(() => _selectedCountry = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: l10n.searchCountryLabel,
                      hintText: l10n.searchCountryHint,
                      prefixIcon: const Icon(Icons.public_rounded),
                      suffixIcon: (_countryController?.text.isNotEmpty ?? false)
                          ? IconButton(
                              onPressed: () {
                                textEditingController.clear();
                                setState(() => _selectedCountry = null);
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  );
                },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: colors.border),
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: colors.primary,
                          ),
                          title: Text(
                            option,
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          _SectionLabel(
            title: l10n.favoriteFoodTitle,
            subtitle: l10n.favoriteFoodSubtitle,
          ),
          const SizedBox(height: 10),
          _MultiChipGroup(
            options: _cuisineOptions,
            selected: _selectedCuisines,
            labelBuilder: l10n.translateOption,
            onToggle: _toggleCuisine,
          ),
          const SizedBox(height: 24),
          _SectionLabel(
            title: l10n.allergiesTitle,
            subtitle: l10n.allergiesSubtitle,
          ),
          const SizedBox(height: 10),
          _MultiChipGroup(
            options: _allergyOptions,
            selected: _selectedAllergies,
            labelBuilder: l10n.translateOption,
            onToggle: _toggleAllergy,
          ),
          const SizedBox(height: 24),
          _SectionLabel(title: l10n.dietTitle, subtitle: l10n.dietSubtitle),
          const SizedBox(height: 10),
          _SingleChipGroup(
            options: _dietOptions,
            selected: _selectedDiet,
            labelBuilder: l10n.translateOption,
            onSelected: (value) => setState(() => _selectedDiet = value),
          ),
          const SizedBox(height: 24),
          _SectionLabel(
            title: l10n.cookingLevelTitle,
            subtitle: l10n.cookingLevelSubtitle,
          ),
          const SizedBox(height: 10),
          _SingleChipGroup(
            options: _cookingLevelOptions,
            selected: _selectedCookingLevel,
            labelBuilder: l10n.translateOption,
            onSelected: (value) =>
                setState(() => _selectedCookingLevel = value),
          ),
          const SizedBox(height: 24),
          _SectionLabel(
            title: l10n.avoidedIngredientsTitle,
            subtitle: l10n.avoidedIngredientsSubtitle,
          ),
          const SizedBox(height: 10),
          Autocomplete<String>(
            optionsBuilder: (textEditingValue) {
              final query = _normalize(textEditingValue.text);
              if (query.isEmpty) {
                return const Iterable<String>.empty();
              }
              return _ingredientCatalog.where((option) {
                final notSelected = !_dislikedIngredients.any(
                  (item) => _normalize(item) == _normalize(option),
                );
                if (!notSelected) return false;
                final translated = _normalize(l10n.translateIngredient(option));
                return _normalize(option).contains(query) ||
                    translated.contains(query);
              });
            },
            displayStringForOption: l10n.translateIngredient,
            onSelected: _addCatalogIngredient,
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
                  _autocompleteController = textEditingController;
                  return TextField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: l10n.searchIngredientLabel,
                      hintText: l10n.searchIngredientHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                  );
                },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: colors.border),
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: colors.primary,
                          ),
                          title: Text(
                            l10n.translateIngredient(option),
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          if (_dislikedIngredients.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _dislikedIngredients.map((tag) {
                return InputChip(
                  label: Text(l10n.translateIngredient(tag)),
                  onDeleted: () => _removeDislikedTag(tag),
                  deleteIconColor: colors.secondary,
                  backgroundColor: colors.surface,
                  side: BorderSide(color: colors.border),
                  labelStyle: TextStyle(
                    color: colors.text,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 32),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      widget.isOnboarding
                          ? l10n.saveAndStart
                          : l10n.saveChanges,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(fontSize: 13, color: colors.secondary)),
      ],
    );
  }
}

class _MultiChipGroup extends StatelessWidget {
  const _MultiChipGroup({
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onToggle,
  });

  final List<String> options;
  final Set<String> selected;
  final String Function(String) labelBuilder;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selected.contains(option);
        return FilterChip(
          label: Text(labelBuilder(option)),
          selected: isSelected,
          onSelected: (_) => onToggle(option),
          selectedColor: colors.primary.withValues(alpha: 0.16),
          checkmarkColor: colors.primary,
          labelStyle: TextStyle(
            color: isSelected ? colors.primaryDark : colors.text,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
          side: BorderSide(color: isSelected ? colors.primary : colors.border),
          backgroundColor: colors.surface,
        );
      }).toList(),
    );
  }
}

class _SingleChipGroup extends StatelessWidget {
  const _SingleChipGroup({
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final String Function(String) labelBuilder;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selected == option;
        return ChoiceChip(
          label: Text(labelBuilder(option)),
          selected: isSelected,
          onSelected: (_) => onSelected(option),
          selectedColor: colors.primary.withValues(alpha: 0.16),
          labelStyle: TextStyle(
            color: isSelected ? colors.primaryDark : colors.text,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
          side: BorderSide(color: isSelected ? colors.primary : colors.border),
          backgroundColor: colors.surface,
        );
      }).toList(),
    );
  }
}
