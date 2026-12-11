import 'package:equatable/equatable.dart';

class UserBalance extends Equatable {
  const UserBalance({
    required this.remainingCredits,
    required this.roleId,
    required this.isUnlimited,
    this.lastRechargedAt,
  });

  final int remainingCredits;
  final int roleId;
  final bool isUnlimited;
  final DateTime? lastRechargedAt;

  bool get shouldShowAds => roleId == 1 && !isUnlimited;

  bool get canGenerateRecipe => isUnlimited || remainingCredits > 0;

  @override
  List<Object?> get props => [
    remainingCredits,
    roleId,
    isUnlimited,
    lastRechargedAt,
  ];
}
