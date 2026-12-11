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

  String get _code => _translations.containsKey(locale.languageCode)
      ? locale.languageCode
      : 'es';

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
  String get homeHeroTitle => _t('home_hero_title');
  String get homeHeroSubtitle => _t('home_hero_subtitle');
  String get homeHeroCta => _t('home_hero_cta');
  String get homeQuickIdeas => _t('home_quick_ideas');
  String get homeRecentRecipes => _t('home_recent_recipes');
  String get homeSeeCalendar => _t('home_see_calendar');
  String get homeEmptyRecipesTitle => _t('home_empty_recipes_title');
  String get homeEmptyRecipesSubtitle => _t('home_empty_recipes_subtitle');
  String get offTopicTitle => _t('off_topic_title');
  String get offTopicMessage => _t('off_topic_message');
  String get exceptionTitle => _t('exception_title');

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
  String get countryTitle => _t('country_title');
  String get countrySubtitle => _t('country_subtitle');
  String get searchCountryLabel => _t('search_country_label');
  String get searchCountryHint => _t('search_country_hint');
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

  // Recipe Generator (Chat)
  String get recipeGeneratorTitle => _t('recipe_generator_title');
  String get recipeGeneratorSubtitle => _t('recipe_generator_subtitle');
  String get timeLabel => _t('time_label');
  String get timeUnder15 => _t('time_under_15');
  String get time30Min => _t('time_30_min');
  String get time1HourPlus => _t('time_1_hour_plus');
  String get chefLabel => _t('chef_label');
  String get chefClassic => _t('chef_classic');
  String get chefHealthy => _t('chef_healthy');
  String get chefQuick => _t('chef_quick');
  String get chefGourmet => _t('chef_gourmet');
  String get chefBudget => _t('chef_budget');
  String get chefVegetarian => _t('chef_vegetarian');
  String get mealTypeLabel => _t('meal_type_label');
  String get mealBreakfast => _t('meal_breakfast');
  String get mealLunch => _t('meal_lunch');
  String get mealDinner => _t('meal_dinner');
  String get mealSnack => _t('meal_snack');
  String get mealDrinks => _t('meal_drinks');
  String get servingsLabel => _t('servings_label');
  String get ingredientsHint => _t('ingredients_hint');
  String get generateRecipeButton => _t('generate_recipe_button');
  String get generatingRecipe => _t('generating_recipe');
  String get addImageTitle => _t('add_image_title');
  String get takePhoto => _t('take_photo');
  String get chooseFromGallery => _t('choose_from_gallery');
  String get listeningHint => _t('listening_hint');
  String get speechNotAvailable => _t('speech_not_available');
  String get emptyInputError => _t('empty_input_error');
  String get serviceNotConnected => _t('service_not_connected');
  String get networkError => _t('network_error');
  String get imagePickError => _t('image_pick_error');
  String get timeoutError => _t('timeout_error');
  String get unauthorizedError => _t('unauthorized_error');
  String get rateLimitError => _t('rate_limit_error');
  String get serverError => _t('server_error');
  String get newRecipeButton => _t('new_recipe_button');
  String get detectedIngredientsLabel => _t('detected_ingredients_label');
  String get generatingRecipeTitle => _t('generating_recipe_title');
  String get generatingRecipeSubtitle => _t('generating_recipe_subtitle');
  String get adSpaceLabel => _t('ad_space_label');
  String get saveRecipeButton => _t('save_recipe_button');
  String get savingRecipeButton => _t('saving_recipe_button');
  String get recipeSavedButton => _t('recipe_saved_button');
  String get recipeSavedSuccess => _t('recipe_saved_success');
  String get improveRecipeButton => _t('improve_recipe_button');
  String get improvePromptHint => _t('improve_prompt_hint');
  String get sendImprovementButton => _t('send_improvement_button');
  String get cancelButton => _t('cancel_button');
  String get noTurnsLeft => _t('no_turns_left');
  String get calendarTitle => _t('calendar_title');
  String get filterAll => _t('filter_all');
  String get filterFavorites => _t('filter_favorites');
  String get noFavoriteRecipesTitle => _t('no_favorite_recipes_title');
  String get noFavoriteRecipesHint => _t('no_favorite_recipes_hint');
  String get noSearchResultsTitle => _t('no_search_results_title');
  String get noSearchResultsHint => _t('no_search_results_hint');
  String get calendarExpandMonth => _t('calendar_expand_month');
  String get calendarCollapseWeek => _t('calendar_collapse_week');
  String get calendarNoRecipesForDay => _t('calendar_no_recipes_for_day');
  String get calendarNoRecipesHint => _t('calendar_no_recipes_hint');
  String get calendarRetry => _t('calendar_retry');
  String get calendarLoadError => _t('calendar_load_error');
  String get ingredientsTitle => _t('ingredients_title');
  String get instructionsTitle => _t('instructions_title');
  String get tipsTitle => _t('tips_title');
  String get savedRecipesTitle => _t('saved_recipes_title');
  String get rateRecipeTitle => _t('rate_recipe_title');
  String get rateRecipeStarsLabel => _t('rate_recipe_stars_label');
  String get rateRecipeCommentLabel => _t('rate_recipe_comment_label');
  String get rateRecipeCommentHint => _t('rate_recipe_comment_hint');
  String get rateRecipeSubmit => _t('rate_recipe_submit');
  String get rateRecipeSelectStars => _t('rate_recipe_select_stars');
  String get rateRecipeSuccess => _t('rate_recipe_success');
  String get rateButton => _t('rate_button');
  String get editRatingButton => _t('edit_rating_button');
  String get unratedBadge => _t('unrated_badge');
  String get saveButtonShort => _t('save_button_short');
  String dailyQuotaRemaining(int count) => (count == 1
          ? _t('daily_quota_singular')
          : _t('daily_quota_plural'))
      .replaceAll('{count}', '$count');
  String get dailyQuotaEmpty => _t('daily_quota_empty');
  String get unlimitedPlanBadge => _t('unlimited_plan_badge');
  String get watchAdForRecipe => _t('watch_ad_for_recipe');
  String get noCreditsTitle => _t('no_credits_title');
  String get noCreditsSubtitle => _t('no_credits_subtitle');
  String get adPlaceholderTitle => _t('ad_placeholder_title');
  String get adPlaceholderSubtitle => _t('ad_placeholder_subtitle');
  String get adFallbackCompleteButton => _t('ad_fallback_complete_button');
  String get adRewardGranted => _t('ad_reward_granted');
  String get adRewardError => _t('ad_reward_error');
  String get adLoading => _t('ad_loading');
  String get adLoadFailed => _t('ad_load_failed');
  String get adRetryButton => _t('ad_retry_button');
  String get adNotCompleted => _t('ad_not_completed');
  String calendarRecipesCount(int count) => count == 1
      ? _t('calendar_recipe_singular').replaceAll('{count}', '$count')
      : _t('calendar_recipe_plural').replaceAll('{count}', '$count');
  String turnInfo(int turn, int remaining) => _t(
    'turn_info',
  ).replaceAll('{turn}', '$turn').replaceAll('{remaining}', '$remaining');
  String servingsCount(int count) => count == 1
      ? _t('servings_singular').replaceAll('{count}', '$count')
      : _t('servings_plural').replaceAll('{count}', '$count');
  String attachedImagesCount(int count) => count == 1
      ? _t('attached_image_singular').replaceAll('{count}', '$count')
      : _t('attached_image_plural').replaceAll('{count}', '$count');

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
    'Mexicana': 'Mexican',
    'Italiana': 'Italian',
    'Asiática': 'Asian',
    'Mediterránea': 'Mediterranean',
    'Española': 'Spanish',
    'Rápida': 'Quick',
    'Tradicional de mi región': 'Traditional from my region',
    // Allergies
    'Ninguna': 'None',
    'Gluten': 'Gluten',
    'Lácteos': 'Dairy',
    'Huevo': 'Egg',
    'Frutos secos': 'Tree nuts',
    'Maní': 'Peanut',
    'Soja': 'Soy',
    'Mariscos': 'Seafood',
    'Pescado': 'Fish',
    'Crustáceos': 'Shellfish',
    'Mostaza': 'Mustard',
    // Diets
    'Sin restricciones': 'No restrictions',
    'Vegetariana': 'Vegetarian',
    'Vegana': 'Vegan',
    'Pescetariana': 'Pescatarian',
    'Keto': 'Keto',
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
      'nav_calendar': 'Mis recetas',
      'nav_chat': 'Generar',
      'nav_profile': 'Mi perfil',
      'greeting': 'Hola, {name} 👋',
      'home_subtitle': '¿Qué cocinaremos hoy con lo que tienes?',
      'search_recipes_hint': 'Buscar mis recetas',
      'ai_suggestion_title': 'Sugerencia IA del día',
      'ai_suggestion_desc':
          'Aquí se presentarán recetas recomendadas basadas en tus ingredientes disponibles.',
      'home_hero_title': '¿Qué tienes en tu cocina hoy?',
      'home_hero_subtitle':
          'Sube una foto de tus ingredientes o descríbelos y crea una receta en segundos.',
      'home_hero_cta': 'Crear receta con IA',
      'home_quick_ideas': 'Ideas rápidas para hoy',
      'home_recent_recipes': 'Tus recetas recientes',
      'home_see_calendar': 'Ver todas',
      'home_empty_recipes_title': 'Aún no tienes recetas guardadas',
      'home_empty_recipes_subtitle':
          'Genera tu primera receta y guárdala para tenerla siempre a mano.',
      'off_topic_title': 'Tema no correspondiente',
      'off_topic_message':
          'Tu solicitud no está relacionada con cocina o recetas. Por favor intenta con ingredientes o platillos.',
      'exception_title': 'No se pudo generar la receta',
      'my_profile': 'Mi perfil',
      'more_options': 'Más opciones',
      'edit_profile': 'Editar perfil',
      'location_undefined': 'País y región',
      'discovering_recipes': 'Descubriendo recetas cerca de ti',
      'my_preferences': 'Mis preferencias',
      'favorite_food': 'Comida favorita',
      'allergies': 'Alergias o intolerancias',
      'diet': 'Tipo de dieta',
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
      'country_title': 'País',
      'country_subtitle':
          'Para mostrar tu ubicación y adaptar recetas regionales.',
      'search_country_label': 'Buscar país',
      'search_country_hint': 'Ej. México, Colombia, España...',
      'favorite_food_title': 'Comida favorita',
      'favorite_food_subtitle': 'Elige una o varias opciones.',
      'allergies_title': 'Alergias o intolerancias',
      'allergies_subtitle':
          'Evitaremos sugerirte recetas con estos ingredientes.',
      'diet_title': 'Tipo de dieta',
      'diet_subtitle': 'Selecciona la que mejor se adapte a ti.',
      'cooking_level_title': 'Nivel en la cocina',
      'cooking_level_subtitle': 'Adaptaremos la dificultad de las recetas.',
      'avoided_ingredients_title':
          'Ingredientes que prefieres evitar (opcional)',
      'avoided_ingredients_subtitle':
          'Busca y selecciona ingredientes de la lista sugerida.',
      'search_ingredient_label': 'Buscar ingrediente a evitar',
      'search_ingredient_hint': 'Ej. cilantro, cebolla, picante...',
      'preferred_language_title': 'Idioma preferido',
      'preferred_language_subtitle':
          'Elige el idioma de la aplicación y de tus recetas.',
      'save_and_start': 'Guardar y comenzar',
      'save_changes': 'Guardar cambios',
      'recipe_generator_title': 'Generador de Recetas',
      'recipe_generator_subtitle':
          'Configura tu receta y cuéntame qué ingredientes tienes.',
      'time_label': 'Tiempo:',
      'time_under_15': '< 15 min',
      'time_30_min': '30 min',
      'time_1_hour_plus': '1h+',
      'chef_label': 'Chef:',
      'chef_classic': 'Clásico',
      'chef_healthy': 'Saludable',
      'chef_quick': 'Rápido y práctico',
      'chef_gourmet': 'Gourmet',
      'chef_budget': 'Económico',
      'chef_vegetarian': 'Vegetariano',
      'meal_type_label': 'Momento de comida:',
      'meal_breakfast': 'Desayuno',
      'meal_lunch': 'Almuerzo',
      'meal_dinner': 'Cena',
      'meal_snack': 'Snack',
      'meal_drinks': 'Bebidas',
      'servings_label': 'Personas:',
      'servings_singular': '{count} persona',
      'servings_plural': '{count} personas',
      'ingredients_hint': 'O escribe tus ingredientes...',
      'generate_recipe_button': 'Generar Receta',
      'generating_recipe': 'Generando receta...',
      'add_image_title': 'Agregar imagen',
      'take_photo': 'Tomar foto',
      'choose_from_gallery': 'Elegir de la galería',
      'listening_hint':
          'Escuchando... habla ahora (puedes editar el texto después)',
      'speech_not_available':
          'El reconocimiento de voz no está disponible en este dispositivo.',
      'empty_input_error':
          'Escribe tus ingredientes, usa el micrófono o sube una imagen.',
      'service_not_connected':
          'Todo listo. Conecta tu servicio de IA en ChatRemoteDataSourceImpl para generar recetas.',
      'network_error': 'Sin conexión a internet.',
      'image_pick_error': 'No se pudo seleccionar la imagen.',
      'attached_image_singular': '{count} imagen adjunta',
      'attached_image_plural': '{count} imágenes adjuntas',
      'timeout_error': 'La solicitud tardó demasiado. Intenta de nuevo.',
      'unauthorized_error': 'Tu sesión expiró. Vuelve a iniciar sesión.',
      'rate_limit_error': 'Demasiadas solicitudes. Espera un momento.',
      'server_error': 'Error en el servidor. Intenta más tarde.',
      'new_recipe_button': 'Nueva Receta',
      'detected_ingredients_label': 'Ingredientes detectados',
      'generating_recipe_title': 'Generando tu receta...',
      'generating_recipe_subtitle':
          'Nuestro chef IA está preparando una receta especial para ti.',
      'ad_space_label': 'Espacio reservado para anuncio',
      'save_recipe_button': 'Guardar receta',
      'saving_recipe_button': 'Guardando...',
      'recipe_saved_button': 'Receta guardada',
      'recipe_saved_success': 'Receta guardada en tu colección',
      'improve_recipe_button': 'Mejorar receta',
      'improve_prompt_hint':
          'Ej. Hazla más picante, sin lácteos, para 4 personas...',
      'send_improvement_button': 'Aplicar mejora',
      'cancel_button': 'Cancelar',
      'no_turns_left': 'Has alcanzado el límite de mejoras para esta receta.',
      'calendar_title': 'Mis recetas',
      'filter_all': 'Ver todas',
      'filter_favorites': 'Favoritas',
      'no_favorite_recipes_title': 'Aún no tienes recetas favoritas',
      'no_favorite_recipes_hint':
          'Guarda o califica tus recetas para verlas aquí.',
      'no_search_results_title': 'Sin resultados',
      'no_search_results_hint': 'Prueba con otro nombre o ingrediente.',
      'calendar_expand_month': 'Ver mes',
      'calendar_collapse_week': 'Ver semana',
      'calendar_no_recipes_for_day': 'No hay recetas guardadas en este día',
      'calendar_no_recipes_hint': 'Genera y guarda una receta para verla aquí.',
      'calendar_retry': 'Reintentar',
      'calendar_load_error': 'No se pudieron cargar tus recetas',
      'ingredients_title': 'Ingredientes',
      'instructions_title': 'Instrucciones',
      'tips_title': 'Tips',
      'calendar_recipe_singular': '{count} receta',
      'calendar_recipe_plural': '{count} recetas',
      'turn_info': 'Turno {turn} · {remaining} intentos restantes',
      'saved_recipes_title': 'Recetas guardadas',
      'rate_recipe_title': 'Calificar receta',
      'rate_recipe_stars_label': 'Tu calificación',
      'rate_recipe_comment_label': 'Comentario (opcional)',
      'rate_recipe_comment_hint': '¿Qué te pareció esta receta?',
      'rate_recipe_submit': 'Guardar calificación',
      'rate_recipe_select_stars': 'Selecciona al menos 1 estrella',
      'rate_recipe_success': 'Calificación guardada',
      'rate_button': 'Calificar',
      'edit_rating_button': 'Editar calificación',
      'unrated_badge': 'Sin calificar',
      'save_button_short': 'Guardar',
      'daily_quota_singular': 'Te queda {count} receta hoy',
      'daily_quota_plural': 'Te quedan {count} recetas hoy',
      'daily_quota_empty': 'Sin recetas gratis hoy',
      'unlimited_plan_badge': 'Plan Ilimitado',
      'watch_ad_for_recipe': 'Ver anuncio (+1 receta)',
      'no_credits_title': 'Límite diario alcanzado',
      'no_credits_subtitle':
          'Ya usaste tus 3 recetas gratis de hoy. Mira un anuncio para desbloquear 1 receta extra.',
      'ad_placeholder_title': 'Espacio para anuncio (Rewarded)',
      'ad_placeholder_subtitle':
          'Aquí se cargará el anuncio de AdMob en producción. Si falla o estás probando, usa el botón de respaldo.',
      'ad_fallback_complete_button': 'Simular anuncio visto (+1 receta)',
      'ad_reward_granted': '¡Ganaste +1 receta extra!',
      'ad_reward_error': 'No se pudo acreditar la receta. Intenta de nuevo.',
      'ad_loading': 'Cargando anuncio...',
      'ad_load_failed': 'No se pudo cargar el anuncio. Intenta de nuevo.',
      'ad_retry_button': 'Reintentar anuncio',
      'ad_not_completed':
          'Debes ver el anuncio completo para obtener +1 receta.',
    },
    'en': {
      'nav_home': 'Home',
      'nav_calendar': 'My recipes',
      'nav_chat': 'Generate',
      'nav_profile': 'My Profile',
      'greeting': 'Hello, {name} 👋',
      'home_subtitle': 'What shall we cook today with what you have?',
      'search_recipes_hint': 'Search my recipes',
      'ai_suggestion_title': 'AI Suggestion of the Day',
      'ai_suggestion_desc':
          'Recommended recipes based on your available ingredients will appear here.',
      'home_hero_title': 'What is in your kitchen today?',
      'home_hero_subtitle':
          'Upload a photo of your ingredients or describe them to create a recipe in seconds.',
      'home_hero_cta': 'Create AI recipe',
      'home_quick_ideas': 'Quick ideas for today',
      'home_recent_recipes': 'Your recent recipes',
      'home_see_calendar': 'See all',
      'home_empty_recipes_title': 'No saved recipes yet',
      'home_empty_recipes_subtitle':
          'Generate your first recipe and save it to keep it handy.',
      'off_topic_title': 'Off-topic request',
      'off_topic_message':
          'Your request is not related to cooking or recipes. Please try with ingredients or dishes.',
      'exception_title': 'Could not generate recipe',
      'my_profile': 'My Profile',
      'more_options': 'More options',
      'edit_profile': 'Edit profile',
      'location_undefined': 'Country and region',
      'discovering_recipes': 'Discovering recipes near you',
      'my_preferences': 'My Preferences',
      'favorite_food': 'Favorite food',
      'allergies': 'Allergies or intolerances',
      'diet': 'Diet type',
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
      'country_title': 'Country',
      'country_subtitle':
          'To show your location and tailor regional recipes.',
      'search_country_label': 'Search country',
      'search_country_hint': 'E.g. Mexico, Colombia, Spain...',
      'favorite_food_title': 'Favorite food',
      'favorite_food_subtitle': 'Choose one or more options.',
      'allergies_title': 'Allergies or intolerances',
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
      'recipe_generator_title': 'Recipe Generator',
      'recipe_generator_subtitle':
          'Configure your recipe and tell me what ingredients you have.',
      'time_label': 'Time:',
      'time_under_15': '< 15 min',
      'time_30_min': '30 min',
      'time_1_hour_plus': '1h+',
      'chef_label': 'Chef:',
      'chef_classic': 'Classic',
      'chef_healthy': 'Healthy',
      'chef_quick': 'Quick & practical',
      'chef_gourmet': 'Gourmet',
      'chef_budget': 'Budget-friendly',
      'chef_vegetarian': 'Vegetarian',
      'meal_type_label': 'Meal time:',
      'meal_breakfast': 'Breakfast',
      'meal_lunch': 'Lunch',
      'meal_dinner': 'Dinner',
      'meal_snack': 'Snack',
      'meal_drinks': 'Drinks',
      'servings_label': 'Servings:',
      'servings_singular': '{count} person',
      'servings_plural': '{count} people',
      'ingredients_hint': 'Or write your ingredients...',
      'generate_recipe_button': 'Generate Recipe',
      'generating_recipe': 'Generating recipe...',
      'add_image_title': 'Add image',
      'take_photo': 'Take photo',
      'choose_from_gallery': 'Choose from gallery',
      'listening_hint':
          'Listening... speak now (you can edit the text afterwards)',
      'speech_not_available':
          'Speech recognition is not available on this device.',
      'empty_input_error':
          'Write your ingredients, use the microphone, or upload an image.',
      'service_not_connected':
          'All set. Connect your AI service in ChatRemoteDataSourceImpl to generate recipes.',
      'network_error': 'No internet connection.',
      'image_pick_error': 'Could not pick the image.',
      'attached_image_singular': '{count} attached image',
      'attached_image_plural': '{count} attached images',
      'timeout_error': 'Request took too long. Please try again.',
      'unauthorized_error': 'Your session expired. Please sign in again.',
      'rate_limit_error': 'Too many requests. Please wait a moment.',
      'server_error': 'Server error. Please try again later.',
      'new_recipe_button': 'New Recipe',
      'detected_ingredients_label': 'Detected Ingredients',
      'generating_recipe_title': 'Generating your recipe...',
      'generating_recipe_subtitle':
          'Our AI chef is crafting a special recipe for you.',
      'ad_space_label': 'Reserved ad space',
      'save_recipe_button': 'Save recipe',
      'saving_recipe_button': 'Saving...',
      'recipe_saved_button': 'Recipe saved',
      'recipe_saved_success': 'Recipe saved to your collection',
      'improve_recipe_button': 'Improve recipe',
      'improve_prompt_hint':
          'E.g. Make it spicier, dairy-free, for 4 people...',
      'send_improvement_button': 'Apply improvement',
      'cancel_button': 'Cancel',
      'no_turns_left':
          'You have reached the improvement limit for this recipe.',
      'calendar_title': 'My recipes',
      'filter_all': 'See all',
      'filter_favorites': 'Favorites',
      'no_favorite_recipes_title': 'No favorite recipes yet',
      'no_favorite_recipes_hint':
          'Save or rate your recipes to see them here.',
      'no_search_results_title': 'No results',
      'no_search_results_hint': 'Try another name or ingredient.',
      'calendar_expand_month': 'Month view',
      'calendar_collapse_week': 'Week view',
      'calendar_no_recipes_for_day': 'No saved recipes for this day',
      'calendar_no_recipes_hint': 'Generate and save a recipe to see it here.',
      'calendar_retry': 'Retry',
      'calendar_load_error': 'Could not load your recipes',
      'ingredients_title': 'Ingredients',
      'instructions_title': 'Instructions',
      'tips_title': 'Tips',
      'calendar_recipe_singular': '{count} recipe',
      'calendar_recipe_plural': '{count} recipes',
      'turn_info': 'Turn {turn} · {remaining} attempts remaining',
      'saved_recipes_title': 'Saved recipes',
      'rate_recipe_title': 'Rate recipe',
      'rate_recipe_stars_label': 'Your rating',
      'rate_recipe_comment_label': 'Comment (optional)',
      'rate_recipe_comment_hint': 'How did you like this recipe?',
      'rate_recipe_submit': 'Save rating',
      'rate_recipe_select_stars': 'Select at least 1 star',
      'rate_recipe_success': 'Rating saved',
      'rate_button': 'Rate',
      'edit_rating_button': 'Edit rating',
      'unrated_badge': 'Not rated',
      'save_button_short': 'Save',
      'daily_quota_singular': '{count} recipe left today',
      'daily_quota_plural': '{count} recipes left today',
      'daily_quota_empty': 'No free recipes left today',
      'unlimited_plan_badge': 'Unlimited Plan',
      'watch_ad_for_recipe': 'Watch ad (+1 recipe)',
      'no_credits_title': 'Daily limit reached',
      'no_credits_subtitle':
          'You have used your 3 free recipes for today. Watch an ad to unlock 1 extra recipe.',
      'ad_placeholder_title': 'Ad space (Rewarded)',
      'ad_placeholder_subtitle':
          'The production AdMob ad will load here. If it fails or during testing, use the fallback button.',
      'ad_fallback_complete_button': 'Simulate ad watched (+1 recipe)',
      'ad_reward_granted': 'You earned +1 extra recipe!',
      'ad_reward_error': 'Could not grant the recipe credit. Please try again.',
      'ad_loading': 'Loading ad...',
      'ad_load_failed': 'Could not load the ad. Please try again.',
      'ad_retry_button': 'Retry ad',
      'ad_not_completed': 'Watch the full ad to earn +1 recipe.',
    },
  };
}
