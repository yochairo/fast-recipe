import 'package:equatable/equatable.dart';

import 'user_preferences.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    this.email,
    this.nickname,
    this.roleId = 1,
    this.preferences = const {},
    this.isActive = true,
    this.language,
    this.timezone,
  });

  final String id;
  final String? email;
  final String? nickname;
  final int roleId;
  final Map<String, dynamic> preferences;
  final bool isActive;
  final String? language;
  final String? timezone;

  UserPreferences get parsedPreferences => UserPreferences.fromMap(preferences);

  bool get isOnboardingCompleted => parsedPreferences.onboardingCompleted;

  bool get needsOnboarding =>
      !isOnboardingCompleted || nickname == null || nickname!.trim().isEmpty;

  String get displayName {
    final trimmedNick = nickname?.trim() ?? '';
    if (trimmedNick.isNotEmpty) return trimmedNick;
    final currentEmail = email ?? '';
    if (currentEmail.isNotEmpty) return currentEmail.split('@').first;
    return 'Invitado';
  }

  UserProfile copyWith({
    String? id,
    String? email,
    String? nickname,
    int? roleId,
    Map<String, dynamic>? preferences,
    bool? isActive,
    String? language,
    String? timezone,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      nickname: nickname ?? this.nickname,
      roleId: roleId ?? this.roleId,
      preferences: preferences ?? this.preferences,
      isActive: isActive ?? this.isActive,
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        nickname,
        roleId,
        preferences,
        isActive,
        language,
        timezone,
      ];
}
