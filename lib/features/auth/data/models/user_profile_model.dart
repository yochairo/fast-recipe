import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    super.email,
    super.nickname,
    super.roleId = 1,
    super.preferences = const {},
    super.isActive = true,
    super.language,
    super.timezone,
  });

  factory UserProfileModel.fromRemote(
    Map<String, dynamic> json, {
    String? email,
  }) {
    return UserProfileModel(
      id: (json['id'] ?? json['id_usuario']) as String,
      email: email,
      nickname: json['nickname'] as String?,
      roleId: ((json['role_id'] ?? json['id_rol']) as num?)?.toInt() ?? 1,
      preferences: (json['preferences'] ?? json['preferencias'])
              is Map<String, dynamic>
          ? ((json['preferences'] ?? json['preferencias'])
              as Map<String, dynamic>)
          : <String, dynamic>{},
      isActive: (json['is_active'] ?? json['activo']) as bool? ?? true,
      language: json['language'] as String?,
      timezone: json['timezone'] as String?,
    );
  }

  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      id: entity.id,
      email: entity.email,
      nickname: entity.nickname,
      roleId: entity.roleId,
      preferences: entity.preferences,
      isActive: entity.isActive,
      language: entity.language,
      timezone: entity.timezone,
    );
  }

  Map<String, dynamic> toRemoteMap() {
    return {
      'id': id,
      'role_id': roleId,
      'preferences': preferences,
      'is_active': isActive,
      if (nickname != null) 'nickname': nickname,
      if (language != null) 'language': language,
      if (timezone != null) 'timezone': timezone,
      if (email != null) 'created_by': email,
      if (email != null) 'updated_by': email,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
