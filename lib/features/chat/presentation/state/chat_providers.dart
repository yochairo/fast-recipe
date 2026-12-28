import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/l10n/locale_provider.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../balance/presentation/state/balance_providers.dart';
import '../../../calendar/presentation/state/calendar_providers.dart';
import '../../../recipes/presentation/providers/recipe_ratings_providers.dart';
import '../../data/datasources/chat_remote_data_source.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/recipe_generation_request.dart';
import '../../domain/entities/recipe_generation_result.dart';
import '../../domain/failures/chat_failure.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/generate_recipe_use_case.dart';
import '../../domain/usecases/save_recipe_use_case.dart';

// ── Input Limits (token cost control) ─────────────────────────────────

abstract final class RecipeInputLimits {
  static const int maxPromptLength = 400;
  static const int maxImprovePromptLength = 250;
}

String _clampPrompt(String prompt, int maxLength) {
  final trimmed = prompt.trim();
  if (trimmed.length <= maxLength) return trimmed;
  return trimmed.substring(0, maxLength);
}

// ── DI Providers ──────────────────────────────────────────────────────

final apiBaseUrlProvider = Provider<String>((ref) {
  return 'https://fast-recipe-back.onrender.com/api/v1';
});

final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSourceImpl(
    supabaseClient: Supabase.instance.client,
    baseUrl: ref.watch(apiBaseUrlProvider),
  );
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(
    remoteDataSource: ref.watch(chatRemoteDataSourceProvider),
  );
});

final generateRecipeFromTextUseCaseProvider =
    Provider<GenerateRecipeFromTextUseCase>((ref) {
      return GenerateRecipeFromTextUseCase(ref.watch(chatRepositoryProvider));
    });

final generateRecipeFromImageUseCaseProvider =
    Provider<GenerateRecipeFromImageUseCase>((ref) {
      return GenerateRecipeFromImageUseCase(ref.watch(chatRepositoryProvider));
    });

final saveRecipeUseCaseProvider = Provider<SaveRecipeUseCase>((ref) {
  return SaveRecipeUseCase(ref.watch(chatRepositoryProvider));
});

// ── Form State (config chips) ─────────────────────────────────────────

class RecipeGeneratorFormState extends Equatable {
  const RecipeGeneratorFormState({
    this.prepTime = PrepTimeOption.under15,
    this.chefStyle = ChefStyleOption.classic,
    this.mealType = MealTypeOption.lunch,
    this.servings = 2,
    this.imagePaths = const [],
  });

  final PrepTimeOption prepTime;
  final ChefStyleOption chefStyle;
  final MealTypeOption mealType;
  final int servings;
  final List<String> imagePaths;

  RecipeGeneratorFormState copyWith({
    PrepTimeOption? prepTime,
    ChefStyleOption? chefStyle,
    MealTypeOption? mealType,
    int? servings,
    List<String>? imagePaths,
  }) {
    return RecipeGeneratorFormState(
      prepTime: prepTime ?? this.prepTime,
      chefStyle: chefStyle ?? this.chefStyle,
      mealType: mealType ?? this.mealType,
      servings: servings ?? this.servings,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }

  @override
  List<Object?> get props => [
    prepTime,
    chefStyle,
    mealType,
    servings,
    imagePaths,
  ];
}

final recipeGeneratorFormProvider =
    NotifierProvider<RecipeGeneratorFormNotifier, RecipeGeneratorFormState>(
      RecipeGeneratorFormNotifier.new,
    );

class RecipeGeneratorFormNotifier extends Notifier<RecipeGeneratorFormState> {
  static const int minServings = 1;
  static const int maxServings = 12;

  @override
  RecipeGeneratorFormState build() => const RecipeGeneratorFormState();

  void setPrepTime(PrepTimeOption v) => state = state.copyWith(prepTime: v);
  void setChefStyle(ChefStyleOption v) => state = state.copyWith(chefStyle: v);
  void setMealType(MealTypeOption v) => state = state.copyWith(mealType: v);

  void incrementServings() {
    if (state.servings >= maxServings) return;
    state = state.copyWith(servings: state.servings + 1);
  }

  void decrementServings() {
    if (state.servings <= minServings) return;
    state = state.copyWith(servings: state.servings - 1);
  }

  void addImages(List<String> paths) {
    if (paths.isEmpty) return;
    final updated = [...state.imagePaths];
    for (final path in paths) {
      if (!updated.contains(path)) updated.add(path);
    }
    state = state.copyWith(imagePaths: updated);
  }

  void removeImageAt(int index) {
    if (index < 0 || index >= state.imagePaths.length) return;
    final updated = [...state.imagePaths]..removeAt(index);
    state = state.copyWith(imagePaths: updated);
  }

  void clearImages() => state = state.copyWith(imagePaths: []);
}

// ── Generator Notifier (calls API, holds session) ─────────────────────

final recipeGeneratorNotifierProvider =
    AsyncNotifierProvider<RecipeGeneratorNotifier, RecipeGenerationResult?>(
      RecipeGeneratorNotifier.new,
    );

class RecipeGeneratorNotifier extends AsyncNotifier<RecipeGenerationResult?> {
  String _sessionId = '';
  String? _lastSavedRecipeId;

  @override
  Future<RecipeGenerationResult?> build() async {
    ref.watch(authNotifierProvider.select((auth) => auth.valueOrNull?.id));
    _sessionId = '';
    _lastSavedRecipeId = null;
    return null;
  }

  /// Current session id (exposed for the UI to know if we are in a session).
  String get sessionId => _sessionId;

  /// Id of the auto-saved recipe in the `recipes` table for the current result.
  String? get lastSavedRecipeId => _lastSavedRecipeId;

  Future<void> _autoSaveIfValid(RecipeGenerationResult result) async {
    final recipe = result.recipe;
    if (recipe == null || result.exceptions.trim().isNotEmpty) return;

    try {
      final languageCode = ref.read(localeProvider).languageCode;
      final id = await ref
          .read(saveRecipeUseCaseProvider)
          .call(recipe: recipe, languageCode: languageCode);
      _lastSavedRecipeId = id;
      ref.invalidate(calendarRecipesProvider);
    } catch (error) {
      debugPrint('Auto-save generated recipe failed: $error');
    }
  }

  RecipeGenerationContext _buildInitialContext(RecipeGeneratorFormState form) {
    final prefs = ref
        .read(authNotifierProvider)
        .asData
        ?.value
        ?.parsedPreferences;
    return RecipeGenerationContext(
      languageCode: ref.read(localeProvider).languageCode,
      prepTime: form.prepTime,
      chefStyle: form.chefStyle,
      mealType: form.mealType,
      servings: form.servings,
      favoriteCuisines: prefs?.favoriteCuisines ?? const [],
      allergies: prefs?.allergies ?? const [],
      dietType: prefs?.dietType,
      cookingLevel: prefs?.cookingLevel,
      dislikedIngredients: prefs?.dislikedIngredients ?? const [],
    );
  }

  Future<void> generate({required String prompt}) async {
    final safePrompt = _clampPrompt(prompt, RecipeInputLimits.maxPromptLength);
    final form = ref.read(recipeGeneratorFormProvider);
    // A new generation from the form always starts a fresh session so an
    // expired or completed session_id is never reused.
    _sessionId = '';
    final initialContext = _buildInitialContext(form);
    _lastSavedRecipeId = null;
    ref.read(recipeSaveNotifierProvider.notifier).reset();

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final balance = await ref.read(balanceNotifierProvider.future);
      if (balance != null && !balance.canGenerateRecipe) {
        throw const ChatFailure('NO_CREDITS_LEFT');
      }

      RecipeGenerationResult result;

      if (form.imagePaths.isNotEmpty) {
        // Use the image endpoint (sends the first image; the backend
        // accepts one image per request via form-data).
        result = await ref
            .read(generateRecipeFromImageUseCaseProvider)
            .call(
              prompt: safePrompt,
              imagePath: form.imagePaths.first,
              sessionId: _sessionId,
              context: initialContext,
            );
      } else {
        result = await ref
            .read(generateRecipeFromTextUseCaseProvider)
            .call(
              prompt: safePrompt,
              sessionId: _sessionId,
              context: initialContext,
            );
      }

      // Persist the session id for subsequent turns.
      _sessionId = result.sessionId;
      await _autoSaveIfValid(result);

      if (result.recipe != null && result.exceptions.trim().isEmpty) {
        await ref.read(balanceNotifierProvider.notifier).consumeCredit();
      }

      return result;
    });
  }

  /// Sends only the improvement prompt along with the active session id.
  Future<void> improve({required String prompt}) async {
    final safePrompt = _clampPrompt(
      prompt,
      RecipeInputLimits.maxImprovePromptLength,
    );
    final previous = state;
    _lastSavedRecipeId = null;
    ref.read(recipeSaveNotifierProvider.notifier).reset();

    state = const AsyncValue<RecipeGenerationResult?>.loading()
        .copyWithPrevious(previous);
    try {
      final result = await ref
          .read(generateRecipeFromTextUseCaseProvider)
          .call(prompt: safePrompt, sessionId: _sessionId);
      _sessionId = result.sessionId;
      await _autoSaveIfValid(result);
      state = AsyncValue.data(result);
    } catch (error, stackTrace) {
      state = AsyncValue<RecipeGenerationResult?>.error(
        error,
        stackTrace,
      ).copyWithPrevious(previous);
    }
  }

  /// Resets session so the next call starts fresh.
  void resetSession() {
    _sessionId = '';
    _lastSavedRecipeId = null;
    state = const AsyncValue.data(null);
    ref.read(recipeSaveNotifierProvider.notifier).reset();
    ref.read(recipeGeneratorFormProvider.notifier).clearImages();
  }
}

// ── Save Recipe Notifier ──────────────────────────────────────────────

final recipeSaveNotifierProvider =
    AsyncNotifierProvider<RecipeSaveNotifier, bool>(RecipeSaveNotifier.new);

class RecipeSaveNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async => false;

  Future<void> save({
    required GeneratedRecipe recipe,
    required String languageCode,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      var recipeId = ref
          .read(recipeGeneratorNotifierProvider.notifier)
          .lastSavedRecipeId;

      if (recipeId == null || recipeId.isEmpty) {
        recipeId = await ref
            .read(saveRecipeUseCaseProvider)
            .call(recipe: recipe, languageCode: languageCode);
        ref.invalidate(calendarRecipesProvider);
      }

      await ref.read(savedRecipeRatingsProvider.notifier).saveRecipe(recipeId);
      return true;
    });
  }

  void reset() {
    state = const AsyncValue.data(false);
  }
}
