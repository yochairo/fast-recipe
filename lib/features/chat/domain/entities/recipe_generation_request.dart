import 'package:equatable/equatable.dart';

enum PrepTimeOption {
  under15('under_15_min'),
  thirtyMin('30_min'),
  oneHourPlus('1_hour_plus');

  const PrepTimeOption(this.key);
  final String key;
}

enum ChefStyleOption {
  classic('classic'),
  healthy('healthy'),
  quick('quick'),
  gourmet('gourmet'),
  budget('budget'),
  vegetarian('vegetarian');

  const ChefStyleOption(this.key);
  final String key;
}

enum MealTypeOption {
  breakfast('breakfast'),
  lunch('lunch'),
  dinner('dinner'),
  snack('snack'),
  drinks('drinks');

  const MealTypeOption(this.key);
  final String key;
}

class RecipeGenerationRequest extends Equatable {
  const RecipeGenerationRequest({
    required this.prompt,
    required this.prepTime,
    required this.chefStyle,
    required this.mealType,
    required this.servings,
    this.imagePaths = const [],
    required this.languageCode,
  });

  final String prompt;
  final PrepTimeOption prepTime;
  final ChefStyleOption chefStyle;
  final MealTypeOption mealType;
  final int servings;
  final List<String> imagePaths;
  final String languageCode;

  RecipeGenerationRequest copyWith({
    String? prompt,
    PrepTimeOption? prepTime,
    ChefStyleOption? chefStyle,
    MealTypeOption? mealType,
    int? servings,
    List<String>? imagePaths,
    String? languageCode,
  }) {
    return RecipeGenerationRequest(
      prompt: prompt ?? this.prompt,
      prepTime: prepTime ?? this.prepTime,
      chefStyle: chefStyle ?? this.chefStyle,
      mealType: mealType ?? this.mealType,
      servings: servings ?? this.servings,
      imagePaths: imagePaths ?? this.imagePaths,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  @override
  List<Object?> get props => [
    prompt,
    prepTime,
    chefStyle,
    mealType,
    servings,
    imagePaths,
    languageCode,
  ];
}

class RecipeGenerationContext extends Equatable {
  const RecipeGenerationContext({
    required this.languageCode,
    required this.prepTime,
    required this.chefStyle,
    required this.mealType,
    required this.servings,
    this.favoriteCuisines = const [],
    this.allergies = const [],
    this.dietType,
    this.cookingLevel,
    this.dislikedIngredients = const [],
  });

  final String languageCode;
  final PrepTimeOption prepTime;
  final ChefStyleOption chefStyle;
  final MealTypeOption mealType;
  final int servings;
  final List<String> favoriteCuisines;
  final List<String> allergies;
  final String? dietType;
  final String? cookingLevel;
  final List<String> dislikedIngredients;

  @override
  List<Object?> get props => [
    languageCode,
    prepTime,
    chefStyle,
    mealType,
    servings,
    favoriteCuisines,
    allergies,
    dietType,
    cookingLevel,
    dislikedIngredients,
  ];
}
