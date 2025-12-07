import 'package:flutter/foundation.dart';
import '../models/goal.dart';
import '../services/storage_service.dart';

class GoalProvider extends ChangeNotifier {
  List<Goal> _goals = [];
  Goal? _activeGoal;

  List<Goal> get goals => _goals;
  Goal? get activeGoal => _activeGoal;

  List<Goal> get pendingGoals =>
      _goals.where((g) => g.status == GoalStatus.pending).toList();

  List<Goal> get activeGoals =>
      _goals.where((g) => g.status == GoalStatus.active).toList();

  List<Goal> get completedGoals =>
      _goals.where((g) => g.status == GoalStatus.completed).toList();

  List<Goal> get todayGoals {
    final now = DateTime.now();
    return _goals.where((g) {
      return g.createdAt.year == now.year &&
          g.createdAt.month == now.month &&
          g.createdAt.day == now.day;
    }).toList();
  }

  // Load all goals
  Future<void> loadGoals() async {
    _goals = StorageService.getAllGoals();
    _activeGoal = _goals.firstWhere(
      (g) => g.status == GoalStatus.active,
      orElse: () => _goals.firstOrNull as Goal,
    );
    notifyListeners();
  }

  // Create new goal
  Future<void> createGoal(Goal goal) async {
    await StorageService.saveGoal(goal);
    _goals.add(goal);
    notifyListeners();
  }

  // Update goal
  Future<void> updateGoal(Goal goal) async {
    await StorageService.saveGoal(goal);
    final index = _goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _goals[index] = goal;
      notifyListeners();
    }
  }

  // Delete goal
  Future<void> deleteGoal(String id) async {
    await StorageService.deleteGoal(id);
    _goals.removeWhere((g) => g.id == id);
    if (_activeGoal?.id == id) {
      _activeGoal = null;
    }
    notifyListeners();
  }

  // Start goal
  Future<void> startGoal(Goal goal) async {
    goal.start();
    _activeGoal = goal;
    await updateGoal(goal);
  }

  // Complete goal
  Future<void> completeGoal(Goal goal) async {
    goal.complete();
    if (_activeGoal?.id == goal.id) {
      _activeGoal = null;
    }
    await updateGoal(goal);
  }

  // Fail goal
  Future<void> failGoal(Goal goal) async {
    goal.fail();
    if (_activeGoal?.id == goal.id) {
      _activeGoal = null;
    }
    await updateGoal(goal);
  }

  // Get statistics
  Map<String, dynamic> getStatistics() {
    final completed = completedGoals;
    final totalMinutes = completed.fold<int>(
      0,
      (sum, goal) => sum + goal.durationMinutes,
    );

    return {
      'totalGoals': _goals.length,
      'completedGoals': completed.length,
      'activeGoals': activeGoals.length,
      'totalMinutes': totalMinutes,
      'successRate': _goals.isEmpty
          ? 0.0
          : (completed.length / _goals.length) * 100,
      'streak': _calculateStreak(),
    };
  }

  // Calculate streak
  int _calculateStreak() {
    final completed = completedGoals
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    if (completed.isEmpty) return 0;

    int streak = 1;
    DateTime lastDate = completed.first.completedAt!;

    for (int i = 1; i < completed.length; i++) {
      final currentDate = completed[i].completedAt!;
      final difference = lastDate.difference(currentDate).inDays;

      if (difference == 1) {
        streak++;
        lastDate = currentDate;
      } else if (difference > 1) {
        break;
      }
    }

    return streak;
  }

  // Get goals by category
  List<Goal> getGoalsByCategory(GoalCategory category) {
    return _goals.where((g) => g.category == category).toList();
  }

  // Get today's completed goals count
  int getTodayCompletedCount() {
    final now = DateTime.now();
    return completedGoals.where((g) {
      return g.completedAt!.year == now.year &&
          g.completedAt!.month == now.month &&
          g.completedAt!.day == now.day;
    }).length;
  }
}
