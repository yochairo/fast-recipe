import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locale_provider.dart';

final l10nProvider = Provider<AppLocalizations>((ref) {
  final locale = ref.watch(localeProvider);
  return AppLocalizations(locale);
});

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  String get _code =>
      _translations.containsKey(locale.languageCode) ? locale.languageCode : 'es';

  String _t(String key) {
    return _translations[_code]?[key] ?? _translations['es']?[key] ?? key;
  }

  // Navigation
  String get navHome => _t('nav_home');
  String get navCalendar => _t('nav_calendar');
  String get navChat => _t('nav_chat');
  String get navProfile => _t('nav_profile');

  // Home / Feed
  String greeting(String name) => _t('greeting').replaceAll('{name}', name);
  String get homeSubtitle => _t('home_subtitle');
  String get searchRecipesHint => _t('search_recipes_hint');
  String get aiSuggestionTitle => _t('ai_suggestion_title');
  String get aiSuggestionDesc => _t('ai_suggestion_desc');

  // Profile
  String get myProfile => _t('my_profile');
  String get moreOptions => _t('more_options');
  String get editProfile => _t('edit_profile');
  String get locationUndefined => _t('location_undefined');
  String get discoveringRecipes => _t('discovering_recipes');
  String get myPreferences => _t('my_preferences');
  String get favoriteFood => _t('favorite_food');
  String get allergies => _t('allergies');
  String get diet => _t('diet');
  String get cookingLevel => _t('cooking_level');
  String get avoid => _t('avoid');
  String get none => _t('none');
  String get unspecified => _t('unspecified');
  String get noRestrictions => _t('no_restrictions');
  String get followedRecipes => _t('followed_recipes');
  String get noFollowedRecipesTitle => _t('no_followed_recipes_title');
  String get noFollowedRecipesSubtitle => _t('no_followed_recipes_subtitle');

  // Settings
  String get settings => _t('settings');
  String get appPreferences => _t('app_preferences');
  String get notifications => _t('notifications');
  String get notificationsSubtitle => _t('notifications_subtitle');
  String get language => _t('language');
  String get selectLanguage => _t('select_language');
  String get theme => _t('theme');
  String get selectTheme => _t('select_theme');
  String get themeLight => _t('theme_light');
  String get themeLightSubtitle => _t('theme_light_subtitle');
  String get themeDark => _t('theme_dark');
  String get themeDarkSubtitle => _t('theme_dark_subtitle');
  String get themeSystem => _t('theme_system');
  String get themeSystemSubtitle => _t('theme_system_subtitle');
  String get accountAndPrivacy => _t('account_and_privacy');
  String get security => _t('security');
  String get securitySubtitle => _t('security_subtitle');
  String get termsAndConditions => _t('terms_and_conditions');
  String get signOut => _t('sign_out');

  // Complete / Edit Profile Form
  String get completeProfileTitle => _t('complete_profile_title');
  String get completeProfileIntro => _t('complete_profile_intro');
  String get profileUpdatedSuccess => _t('profile_updated_success');
  String get nicknameTitle => _t('nickname_title');
  String get nicknameSubtitle => _t('nickname_subtitle');
  String get nicknameLabel => _t('nickname_label');
  String get nicknameRequiredError => _t('nickname_required_error');
  String get nicknameMinLengthError => _t('nickname_min_length_error');
  String get favoriteFoodTitle => _t('favorite_food_title');
  String get favoriteFoodSubtitle => _t('favorite_food_subtitle');
  String get allergiesTitle => _t('allergies_title');
  String get allergiesSubtitle => _t('allergies_subtitle');
  String get dietTitle => _t('diet_title');
  String get dietSubtitle => _t('diet_subtitle');
  String get cookingLevelTitle => _t('cooking_level_title');
  String get cookingLevelSubtitle => _t('cooking_level_subtitle');
  String get avoidedIngredientsTitle => _t('avoided_ingredients_title');
  String get avoidedIngredientsSubtitle => _t('avoided_ingredients_subtitle');
  String get searchIngredientLabel => _t('search_ingredient_label');
  String get searchIngredientHint => _t('search_ingredient_hint');
  String get preferredLanguageTitle => _t('preferred_language_title');
  String get preferredLanguageSubtitle => _t('preferred_language_subtitle');
  String get saveAndStart => _t('save_and_start');
  String get saveChanges => _t('save_changes');

  String translateOption(String value) {
    if (_code == 'es') return value;
    return _optionEn[value] ?? value;
  }

  String translateIngredient(String value) {
    if (_code == 'es') return value;
    return _ingredientEn[value] ?? value;
  }

  List<String> translateOptions(List<String> values) =>
      values.map(translateOption).toList();

  List<String> translateIngredients(List<String> values) =>
      values.map(translateIngredient).toList();

  static const Map<String, String> _optionEn = {
    // Cuisines
    'Italiana': 'Italian',
    'Mexicana': 'Mexican',
    'Asiática': 'Asian',
    'Mediterránea': 'Mediterranean',
    'Casera': 'Homemade',
    'Saludable': 'Healthy',
    'Rápida': 'Quick',
    'Postres': 'Desserts',
    'Parrilla': 'Grill / BBQ',
    'Mariscos': 'Seafood',
    // Allergies
    'Ninguna': 'None',
    'Gluten': 'Gluten',
    'Lácteos': 'Dairy',
    'Frutos secos': 'Tree nuts',
    'Huevo': 'Egg',
    'Soja': 'Soy',
    'Maní': 'Peanut',
    // Diets
    'Sin restricciones': 'No restrictions',
    'Vegetariana': 'Vegetarian',
    'Vegana': 'Vegan',
    'Keto': 'Keto',
    'Baja en calorías': 'Low calorie',
    'Alta en proteína': 'High protein',
    // Cooking levels
    'Principiante': 'Beginner',
    'Intermedio': 'Intermediate',
    'Avanzado': 'Advanced',
  };

  static const Map<String, String> _ingredientEn = {
    'Aceitunas': 'Olives',
    'Aguacate': 'Avocado',
    'Ají / Picante': 'Chili / Spicy',
    'Ajo': 'Garlic',
    'Alcachofa': 'Artichoke',
    'Alcohol': 'Alcohol',
    'Almendras': 'Almonds',
    'Apio': 'Celery',
    'Atún': 'Tuna',
    'Azúcar añadida': 'Added sugar',
    'Berenjena': 'Eggplant',
    'Brócoli': 'Broccoli',
    'Café': 'Coffee',
    'Calabacín': 'Zucchini',
    'Camarones': 'Shrimp',
    'Canela': 'Cinnamon',
    'Cebolla': 'Onion',
    'Cerdo': 'Pork',
    'Champiñones': 'Mushrooms',
    'Chocolate': 'Chocolate',
    'Cilantro': 'Cilantro',
    'Coco': 'Coconut',
    'Coliflor': 'Cauliflower',
    'Comino': 'Cumin',
    'Cordero': 'Lamb',
    'Crema de leche': 'Heavy cream',
    'Espinaca': 'Spinach',
    'Frijoles': 'Beans',
    'Frutos secos': 'Tree nuts',
    'Garbanzos': 'Chickpeas',
    'Gluten': 'Gluten',
    'Huevo': 'Egg',
    'Jengibre': 'Ginger',
    'Lácteos': 'Dairy',
    'Leche': 'Milk',
    'Lentejas': 'Lentils',
    'Maíz': 'Corn',
    'Maní': 'Peanut',
    'Mantequilla': 'Butter',
    'Mariscos': 'Seafood',
    'Mayonesa': 'Mayonnaise',
    'Miel': 'Honey',
    'Mostaza': 'Mustard',
    'Nueces': 'Walnuts',
    'Pasas': 'Raisins',
    'Pavo': 'Turkey',
    'Pepino': 'Cucumber',
    'Perejil': 'Parsley',
    'Pescado': 'Fish',
    'Pimentón': 'Bell pepper',
    'Pimienta': 'Pepper',
    'Piña': 'Pineapple',
    'Pollo': 'Chicken',
    'Queso': 'Cheese',
    'Remolacha': 'Beetroot',
    'Repollo': 'Cabbage',
    'Res': 'Beef',
    'Salmón': 'Salmon',
    'Sésamo': 'Sesame',
    'Soja': 'Soy',
    'Tofu': 'Tofu',
    'Tomate': 'Tomato',
    'Trigo': 'Wheat',
    'Vísceras': 'Offal',
    'Yogur': 'Yogurt',
    'Zanahoria': 'Carrot',
  };

  static const Map<String, Map<String, String>> _translations = {
    'es': {
      'nav_home': 'Inicio',
      'nav_calendar': 'Calendario',
      'nav_chat': 'Chat IA',
      'nav_profile': 'Mi perfil',
      'greeting': 'Hola, {name} 👋',
      'home_subtitle': '¿Qué cocinaremos hoy con lo que tienes?',
      'search_recipes_hint': 'Buscar recetas o ingredientes...',
      'ai_suggestion_title': 'Sugerencia IA del día',
      'ai_suggestion_desc':
          'Aquí se presentarán recetas recomendadas basadas en tus ingredientes disponibles.',
      'my_profile': 'Mi perfil',
      'more_options': 'Más opciones',
      'edit_profile': 'Editar perfil',
      'location_undefined': 'Ubicación no definida',
      'discovering_recipes': 'Descubriendo recetas cerca de ti',
      'my_preferences': 'Mis preferencias',
      'favorite_food': 'Comida favorita',
      'allergies': 'Alergias',
      'diet': 'Alimentación',
      'cooking_level': 'Nivel de cocina',
      'avoid': 'Evitar',
      'none': 'Ninguna',
      'unspecified': 'Sin especificar',
      'no_restrictions': 'Sin restricciones',
      'followed_recipes': 'Recetas que sigues',
      'no_followed_recipes_title': 'Aún no sigues ninguna receta',
      'no_followed_recipes_subtitle':
          'Guarda o sigue recetas para verlas rápidamente aquí.',
      'settings': 'Configuración',
      'app_preferences': 'Preferencias de la aplicación',
      'notifications': 'Notificaciones',
      'notifications_subtitle': 'Recordatorios de comidas y recetas',
      'language': 'Idioma',
      'select_language': 'Seleccionar idioma',
      'theme': 'Tema',
      'select_theme': 'Seleccionar tema',
      'theme_light': 'Claro',
      'theme_light_subtitle': 'Fondo blanco con tonos verdes',
      'theme_dark': 'Oscuro',
      'theme_dark_subtitle': 'Fondo oscuro con tonos menta',
      'theme_system': 'Automático (sistema)',
      'theme_system_subtitle': 'Se adapta al modo del dispositivo',
      'account_and_privacy': 'Cuenta y Privacidad',
      'security': 'Seguridad',
      'security_subtitle': 'Cambiar contraseña y accesos',
      'terms_and_conditions': 'Términos y Condiciones',
      'sign_out': 'Cerrar sesión',
      'complete_profile_title': 'Completa tu perfil',
      'complete_profile_intro':
          'Cuéntanos un poco sobre tus gustos y alergias para personalizar tus recetas con IA.',
      'profile_updated_success': 'Perfil actualizado correctamente',
      'nickname_title': 'Apodo o Nickname',
      'nickname_subtitle':
          'Así te llamaremos en la app en lugar de usar tu correo.',
      'nickname_label': 'Tu apodo',
      'nickname_required_error': 'Por favor ingresa un apodo',
      'nickname_min_length_error': 'El apodo debe tener al menos 2 caracteres',
      'favorite_food_title': '¿Qué tipo de comida te gusta?',
      'favorite_food_subtitle': 'Elige una o varias opciones.',
      'allergies_title': '¿Tienes alergias o intolerancias?',
      'allergies_subtitle':
          'Evitaremos sugerirte recetas con estos ingredientes.',
      'diet_title': 'Tipo de alimentación',
      'diet_subtitle': 'Selecciona la que mejor se adapte a ti.',
      'cooking_level_title': 'Nivel en la cocina',
      'cooking_level_subtitle': 'Adaptaremos la dificultad de las recetas.',
      'avoided_ingredients_title': 'Ingredientes que prefieres evitar (opcional)',
      'avoided_ingredients_subtitle':
          'Busca y selecciona ingredientes de la lista sugerida.',
      'search_ingredient_label': 'Buscar ingrediente a evitar',
      'search_ingredient_hint': 'Ej. cilantro, cebolla, picante...',
      'preferred_language_title': 'Idioma preferido',
      'preferred_language_subtitle':
          'Elige el idioma de la aplicación y de tus recetas.',
      'save_and_start': 'Guardar y comenzar',
      'save_changes': 'Guardar cambios',
    },
    'en': {
      'nav_home': 'Home',
      'nav_calendar': 'Calendar',
      'nav_chat': 'AI Chat',
      'nav_profile': 'My Profile',
      'greeting': 'Hello, {name} 👋',
      'home_subtitle': 'What shall we cook today with what you have?',
      'search_recipes_hint': 'Search recipes or ingredients...',
      'ai_suggestion_title': 'AI Suggestion of the Day',
      'ai_suggestion_desc':
          'Recommended recipes based on your available ingredients will appear here.',
      'my_profile': 'My Profile',
      'more_options': 'More options',
      'edit_profile': 'Edit profile',
      'location_undefined': 'Location not set',
      'discovering_recipes': 'Discovering recipes near you',
      'my_preferences': 'My Preferences',
      'favorite_food': 'Favorite food',
      'allergies': 'Allergies',
      'diet': 'Diet',
      'cooking_level': 'Cooking level',
      'avoid': 'Avoid',
      'none': 'None',
      'unspecified': 'Not specified',
      'no_restrictions': 'No restrictions',
      'followed_recipes': 'Recipes you follow',
      'no_followed_recipes_title': 'You are not following any recipes yet',
      'no_followed_recipes_subtitle':
          'Save or follow recipes to quickly find them here.',
      'settings': 'Settings',
      'app_preferences': 'App Preferences',
      'notifications': 'Notifications',
      'notifications_subtitle': 'Meal and recipe reminders',
      'language': 'Language',
      'select_language': 'Select language',
      'theme': 'Theme',
      'select_theme': 'Select theme',
      'theme_light': 'Light',
      'theme_light_subtitle': 'White background with green tones',
      'theme_dark': 'Dark',
      'theme_dark_subtitle': 'Dark background with mint tones',
      'theme_system': 'Automatic (system)',
      'theme_system_subtitle': 'Adapts to your device mode',
      'account_and_privacy': 'Account & Privacy',
      'security': 'Security',
      'security_subtitle': 'Change password and access',
      'terms_and_conditions': 'Terms & Conditions',
      'sign_out': 'Sign Out',
      'complete_profile_title': 'Complete your profile',
      'complete_profile_intro':
          'Tell us a bit about your tastes and allergies so we can personalize your AI recipes.',
      'profile_updated_success': 'Profile updated successfully',
      'nickname_title': 'Nickname',
      'nickname_subtitle':
          'This is how we will call you in the app instead of your email.',
      'nickname_label': 'Your nickname',
      'nickname_required_error': 'Please enter a nickname',
      'nickname_min_length_error': 'Nickname must be at least 2 characters',
      'favorite_food_title': 'What kind of food do you like?',
      'favorite_food_subtitle': 'Choose one or more options.',
      'allergies_title': 'Do you have any allergies or intolerances?',
      'allergies_subtitle':
          'We will avoid suggesting recipes with these ingredients.',
      'diet_title': 'Diet type',
      'diet_subtitle': 'Select the one that best suits you.',
      'cooking_level_title': 'Cooking level',
      'cooking_level_subtitle': 'We will adapt recipe difficulty for you.',
      'avoided_ingredients_title': 'Ingredients you prefer to avoid (optional)',
      'avoided_ingredients_subtitle':
          'Search and select ingredients from the suggested list.',
      'search_ingredient_label': 'Search ingredient to avoid',
      'search_ingredient_hint': 'E.g. cilantro, onion, spicy...',
      'preferred_language_title': 'Preferred language',
      'preferred_language_subtitle':
          'Choose the language for the app and your recipes.',
      'save_and_start': 'Save and start',
      'save_changes': 'Save changes',
    },
  };
}
