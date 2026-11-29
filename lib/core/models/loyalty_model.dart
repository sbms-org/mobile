class LoyaltyPoints {
  final String id;
  final String userId;
  final int pointsBalance;
  final int lifetimePoints;
  final String tier;

  const LoyaltyPoints({
    required this.id,
    required this.userId,
    this.pointsBalance = 0,
    this.lifetimePoints = 0,
    this.tier = 'bronze',
  });

  factory LoyaltyPoints.fromJson(Map<String, dynamic> json) {
    return LoyaltyPoints(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      pointsBalance: (json['points_balance'] as num?)?.toInt() ?? 0,
      lifetimePoints: (json['lifetime_points'] as num?)?.toInt() ?? 0,
      tier: (json['tier'] as String?) ?? 'bronze',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'points_balance': pointsBalance,
        'lifetime_points': lifetimePoints,
        'tier': tier,
      };
}

class LoyaltyTransaction {
  final String id;
  final String userId;
  final int points;
  final String type;
  final String? referenceType;
  final String? referenceId;
  final String? description;
  final DateTime createdAt;

  const LoyaltyTransaction({
    required this.id,
    required this.userId,
    required this.points,
    required this.type,
    this.referenceType,
    this.referenceId,
    this.description,
    required this.createdAt,
  });

  factory LoyaltyTransaction.fromJson(Map<String, dynamic> json) {
    return LoyaltyTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      points: (json['points'] as num).toInt(),
      type: json['type'] as String,
      referenceType: json['reference_type'] as String?,
      referenceId: json['reference_id'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'points': points,
        'type': type,
        'reference_type': referenceType,
        'reference_id': referenceId,
        'description': description,
        'created_at': createdAt.toIso8601String(),
      };
}
