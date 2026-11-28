import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/calendar_remote_data_source.dart';
import '../../data/repositories/calendar_repository_impl.dart';
import '../../domain/entities/saved_recipe.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../../domain/usecases/get_user_recipes_use_case.dart';

// ── DI Providers ──────────────────────────────────────────────────────

final calendarRemoteDataSourceProvider = Provider<CalendarRemoteDataSource>((
  ref,
) {
  return CalendarRemoteDataSourceImpl(supabaseClient: Supabase.instance.client);
});

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepositoryImpl(
    remoteDataSource: ref.watch(calendarRemoteDataSourceProvider),
  );
});

final getUserRecipesUseCaseProvider = Provider<GetUserRecipesUseCase>((ref) {
  return GetUserRecipesUseCase(ref.watch(calendarRepositoryProvider));
});

// ── State Providers ───────────────────────────────────────────────────

final calendarRecipesProvider =
    AsyncNotifierProvider<CalendarRecipesNotifier, List<SavedRecipe>>(
      CalendarRecipesNotifier.new,
    );

class CalendarRecipesNotifier extends AsyncNotifier<List<SavedRecipe>> {
  @override
  Future<List<SavedRecipe>> build() async {
    return ref.watch(getUserRecipesUseCaseProvider).call();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(getUserRecipesUseCaseProvider).call(),
    );
  }
}

final selectedCalendarDayProvider =
    NotifierProvider<SelectedCalendarDayNotifier, DateTime>(
      SelectedCalendarDayNotifier.new,
    );

class SelectedCalendarDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void selectDay(DateTime day) {
    state = DateTime(day.year, day.month, day.day);
  }
}

final focusedCalendarMonthProvider =
    NotifierProvider<FocusedCalendarMonthNotifier, DateTime>(
      FocusedCalendarMonthNotifier.new,
    );

class FocusedCalendarMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1, 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1, 1);
  }
}
