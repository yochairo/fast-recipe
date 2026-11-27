import 'package:fast_recipe/features/auth/data/models/user_profile_model.dart';
import 'package:fast_recipe/features/auth/domain/entities/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfile & UserProfileModel', () {
    test('instantiates correctly with default roleId 1', () {
      const user = UserProfile(id: 'uuid-123', email: 'test@example.com');
      expect(user.roleId, 1);
      expect(user.isActive, true);
      expect(user.preferences, isEmpty);
    });

    test('UserProfileModel fromRemote maps SQL users schema correctly', () {
      final remoteJson = {
        'id': 'uuid-456',
        'role_id': 1,
        'preferences': {'vegetarian': true},
        'is_active': true,
      };

      final model = UserProfileModel.fromRemote(
        remoteJson,
        email: 'chef@example.com',
      );

      expect(model.id, 'uuid-456');
      expect(model.roleId, 1);
      expect(model.email, 'chef@example.com');
      expect(model.preferences['vegetarian'], true);
      expect(model.isActive, true);
    });

    test('UserProfileModel toRemoteMap exports matching fields', () {
      const model = UserProfileModel(
        id: 'uuid-789',
        email: 'user@example.com',
        roleId: 1,
        preferences: {'spicy': false},
        isActive: true,
      );

      final map = model.toRemoteMap();

      expect(map['id'], 'uuid-789');
      expect(map['role_id'], 1);
      expect(map['preferences'], {'spicy': false});
      expect(map['is_active'], true);
      expect(map['created_by'], 'user@example.com');
    });
  });
}

