import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/gamification.dart';
import '../services/database_service.dart';

class GamificationProvider with ChangeNotifier {
  final DatabaseService _databaseService;
  final String userId = 'default_user'; // Single user app for now

  UserPoints? _userPoints;
  List<Achievement> _achievements = [];
  List<Challenge> _challenges = [];
  bool _isLoading = false;
  String? _error;

  GamificationProvider(this._databaseService);

  UserPoints? get userPoints => _userPoints;
  List<Achievement> get achievements => _achievements;
  List<Challenge> get activeChallenges =>
      _challenges.where((c) => c.isActive).toList();
  List<Challenge> get completedChallenges =>
      _challenges.where((c) => c.isCompleted).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadGamificationData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userPoints = await _databaseService.getUserPoints(userId);
      _achievements = await _databaseService.getAchievements(userId);
      _challenges = await _databaseService.getChallenges();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load gamification data: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkAndAwardPoints(
    String action, {
    Map<String, dynamic>? data,
  }) async {
    try {
      switch (action) {
        case 'add_transaction':
          await _databaseService.addPoints(userId, 10);
          await _checkFirstTransactionAchievement();
          break;

        case 'add_budget':
          await _databaseService.addPoints(userId, 50);
          await _checkFirstBudgetAchievement();
          break;

        case 'stay_under_budget':
          final category = data?['category'] as String?;
          await _databaseService.addPoints(userId, 200);
          await _unlockAchievement(
            AchievementType.stayUnderBudget,
            'Budget Champion',
            'Stayed under budget for $category',
            200,
            'emoji_events',
          );
          break;

        case 'no_spend_day':
          await _databaseService.addPoints(userId, 500);
          await _unlockAchievement(
            AchievementType.noSpendDay,
            'No Spend Day',
            'Completed a full day with zero expenses',
            500,
            'block',
          );
          break;

        case 'multiple_income_streams':
          final streamCount = data?['streams'] as int? ?? 0;
          await _databaseService.addPoints(userId, 300);
          await _unlockAchievement(
            AchievementType.multipleIncomeStreams,
            'Diversified Income',
            'Created $streamCount income streams',
            300,
            'account_balance_wallet',
          );
          break;

        case 'first_non_salary_income':
          await _databaseService.addPoints(userId, 500);
          await _unlockAchievement(
            AchievementType.entrepreneur,
            'The Entrepreneur',
            'Added your first non-salary income',
            500,
            'business_center',
          );
          break;
      }

      await loadGamificationData();
    } catch (e) {
      _error = 'Failed to award points: $e';
      notifyListeners();
    }
  }

  Future<void> _checkFirstTransactionAchievement() async {
    final hasAchievement = _achievements.any(
      (a) => a.type == AchievementType.firstTransaction,
    );

    if (!hasAchievement) {
      await _unlockAchievement(
        AchievementType.firstTransaction,
        'Getting Started',
        'Added your first transaction',
        10,
        'add_circle',
      );
    }
  }

  Future<void> _checkFirstBudgetAchievement() async {
    final hasAchievement = _achievements.any(
      (a) => a.type == AchievementType.firstBudget,
    );

    if (!hasAchievement) {
      await _unlockAchievement(
        AchievementType.firstBudget,
        'Budget Planner',
        'Set up your first budget',
        50,
        'account_balance',
      );
    }
  }

  Future<void> _unlockAchievement(
    AchievementType type,
    String title,
    String description,
    int points,
    String iconName,
  ) async {
    final achievement = Achievement(
      id: const Uuid().v4(),
      userId: userId,
      type: type,
      title: title,
      description: description,
      points: points,
      unlockedAt: DateTime.now(),
      iconName: iconName,
    );

    await _databaseService.unlockAchievement(achievement);
  }

  Future<void> createMonthlyChallenge(
    String title,
    String description,
    int targetValue,
    String type,
  ) async {
    try {
      final now = DateTime.now();
      final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final challenge = Challenge(
        id: const Uuid().v4(),
        title: title,
        description: description,
        targetValue: targetValue,
        currentValue: 0,
        rewardPoints: targetValue ~/ 10, // 10% of target as reward
        startDate: now,
        endDate: endOfMonth,
        isCompleted: false,
        type: type,
      );

      await _databaseService.insertChallenge(challenge);
      await loadGamificationData();
    } catch (e) {
      _error = 'Failed to create challenge: $e';
      notifyListeners();
    }
  }

  Future<void> updateChallengeProgress(String challengeId, int newValue) async {
    try {
      final challenge = _challenges.firstWhere((c) => c.id == challengeId);
      final updated = challenge.copyWith(currentValue: newValue);

      if (newValue >= challenge.targetValue && !challenge.isCompleted) {
        await _databaseService.completeChallenge(updated, userId);
      } else {
        await _databaseService.updateChallenge(updated);
      }

      await loadGamificationData();
    } catch (e) {
      _error = 'Failed to update challenge: $e';
      notifyListeners();
    }
  }

  Future<void> checkNoSpendDayChallenge(DateTime date) async {
    try {
      final expenseCount = await _databaseService.checkNoSpendDay(date);

      if (expenseCount == 0) {
        await checkAndAwardPoints('no_spend_day');
      }
    } catch (e) {
      _error = 'Failed to check no spend day: $e';
    }
  }
}
