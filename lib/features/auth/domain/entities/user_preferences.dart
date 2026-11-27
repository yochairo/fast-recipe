import 'package:equatable/equatable.dart';

class UserPreferences extends Equatable {
  const UserPreferences({
    this.favoriteCuisines = const [],
    this.allergies = const [],
    this.dietType,
    this.cookingLevel,
    this.dislikedIngredients = const [],
    this.onboardingCompleted = false,
  });

  final List<String> favoriteCuisines;
  final List<String> allergies;
  final String? dietType;
  final String? cookingLevel;
  final List<String> dislikedIngredients;
  final bool onboardingCompleted;

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      favoriteCuisines: _stringList(map['favorite_cuisines']),
      allergies: _stringList(map['allergies']),
      dietType: map['diet_type'] as String?,
      cookingLevel: map['cooking_level'] as String?,
      dislikedIngredients: _stringList(map['disliked_ingredients']),
      onboardingCompleted: map['onboarding_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'favorite_cuisines': favoriteCuisines,
      'allergies': allergies,
      if (dietType != null) 'diet_type': dietType,
      if (cookingLevel != null) 'cooking_level': cookingLevel,
      'disliked_ingredients': dislikedIngredients,
      'onboarding_completed': onboardingCompleted,
    };
  }

  UserPreferences copyWith({
    List<String>? favoriteCuisines,
    List<String>? allergies,
    String? dietType,
    String? cookingLevel,
    List<String>? dislikedIngredients,
    bool? onboardingCompleted,
  }) {
    return UserPreferences(
      favoriteCuisines: favoriteCuisines ?? this.favoriteCuisines,
      allergies: allergies ?? this.allergies,
      dietType: dietType ?? this.dietType,
      cookingLevel: cookingLevel ?? this.cookingLevel,
      dislikedIngredients: dislikedIngredients ?? this.dislikedIngredients,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return const [];
  }

  @override
  List<Object?> get props => [
        favoriteCuisines,
        allergies,
        dietType,
        cookingLevel,
        dislikedIngredients,
        onboardingCompleted,
      ];
}
