enum AchievementType {
  firstTransaction,
  firstBudget,
  stayUnderBudget,
  noSpendDay,
  savingsStreak,
  multipleIncomeStreams,
  entrepreneur,
  monthlyGoal,
}

class Achievement {
  final String id;
  final String userId;
  final AchievementType type;
  final String title;
  final String description;
  final int points;
  final DateTime unlockedAt;
  final String iconName;

  const Achievement({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.description,
    required this.points,
    required this.unlockedAt,
    required this.iconName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.name,
      'title': title,
      'description': description,
      'points': points,
      'unlocked_at': unlockedAt.millisecondsSinceEpoch,
      'icon_name': iconName,
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'],
      userId: map['user_id'],
      type: AchievementType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AchievementType.firstTransaction,
      ),
      title: map['title'],
      description: map['description'],
      points: map['points'],
      unlockedAt: DateTime.fromMillisecondsSinceEpoch(map['unlocked_at']),
      iconName: map['icon_name'],
    );
  }
}

class UserPoints {
  final String id;
  final String userId;
  final int totalPoints;
  final int level;
  final DateTime lastUpdated;

  const UserPoints({
    required this.id,
    required this.userId,
    required this.totalPoints,
    required this.level,
    required this.lastUpdated,
  });

  int get pointsToNextLevel {
    return ((level + 1) * 100) - (totalPoints % ((level + 1) * 100));
  }

  double get progressToNextLevel {
    final pointsInCurrentLevel = totalPoints % ((level + 1) * 100);
    return pointsInCurrentLevel / ((level + 1) * 100);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'total_points': totalPoints,
      'level': level,
      'last_updated': lastUpdated.millisecondsSinceEpoch,
    };
  }

  factory UserPoints.fromMap(Map<String, dynamic> map) {
    return UserPoints(
      id: map['id'],
      userId: map['user_id'],
      totalPoints: map['total_points'],
      level: map['level'],
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(map['last_updated']),
    );
  }

  UserPoints copyWith({
    String? id,
    String? userId,
    int? totalPoints,
    int? level,
    DateTime? lastUpdated,
  }) {
    return UserPoints(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalPoints: totalPoints ?? this.totalPoints,
      level: level ?? this.level,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class Challenge {
  final String id;
  final String title;
  final String description;
  final int targetValue;
  final int currentValue;
  final int rewardPoints;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;
  final String type; // 'budget', 'savings', 'no_spend', 'income'

  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.rewardPoints,
    required this.startDate,
    required this.endDate,
    required this.isCompleted,
    required this.type,
  });

  double get progress {
    if (targetValue == 0) return 0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isActive => !isCompleted && !isExpired;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'target_value': targetValue,
      'current_value': currentValue,
      'reward_points': rewardPoints,
      'start_date': startDate.millisecondsSinceEpoch,
      'end_date': endDate.millisecondsSinceEpoch,
      'is_completed': isCompleted ? 1 : 0,
      'type': type,
    };
  }

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      targetValue: map['target_value'],
      currentValue: map['current_value'],
      rewardPoints: map['reward_points'],
      startDate: DateTime.fromMillisecondsSinceEpoch(map['start_date']),
      endDate: DateTime.fromMillisecondsSinceEpoch(map['end_date']),
      isCompleted: map['is_completed'] == 1,
      type: map['type'],
    );
  }

  Challenge copyWith({
    String? id,
    String? title,
    String? description,
    int? targetValue,
    int? currentValue,
    int? rewardPoints,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCompleted,
    String? type,
  }) {
    return Challenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCompleted: isCompleted ?? this.isCompleted,
      type: type ?? this.type,
    );
  }
}
