import '../../domain/entities/user_balance.dart';

class UserBalanceModel extends UserBalance {
  const UserBalanceModel({
    required super.remainingCredits,
    required super.roleId,
    required super.isUnlimited,
    super.lastRechargedAt,
  });

  factory UserBalanceModel.fromRemote(Map<String, dynamic> json) {
    final lastRechargedRaw = json['last_recharged_at'] as String?;
    return UserBalanceModel(
      remainingCredits: (json['remaining_credits'] as num?)?.toInt() ?? 0,
      roleId: (json['role_id'] as num?)?.toInt() ?? 1,
      isUnlimited: json['is_unlimited'] as bool? ?? false,
      lastRechargedAt: lastRechargedRaw != null
          ? DateTime.tryParse(lastRechargedRaw)
          : null,
    );
  }
}
