import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/goal.dart';

class StorageService {
  static const String _goalsBoxName = 'goals';
  static const String _settingsBoxName = 'settings';

  static Box<Goal>? _goalsBox;
  static SharedPreferences? _prefs;

  // Initialize Storage
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(GoalAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GoalStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(GoalCategoryAdapter());
    }

    // Open Boxes
    _goalsBox = await Hive.openBox<Goal>(_goalsBoxName);
    _prefs = await SharedPreferences.getInstance();
  }

  // Goals CRUD Operations
  static Future<void> saveGoal(Goal goal) async {
    await _goalsBox?.put(goal.id, goal);
  }

  static Future<void> deleteGoal(String id) async {
    await _goalsBox?.delete(id);
  }

  static Goal? getGoal(String id) {
    return _goalsBox?.get(id);
  }

  static List<Goal> getAllGoals() {
    return _goalsBox?.values.toList() ?? [];
  }

  static List<Goal> getActiveGoals() {
    return getAllGoals()
        .where((goal) => goal.status == GoalStatus.active)
        .toList();
  }

  static List<Goal> getCompletedGoals() {
    return getAllGoals()
        .where((goal) => goal.status == GoalStatus.completed)
        .toList();
  }

  static List<Goal> getPendingGoals() {
    return getAllGoals()
        .where((goal) => goal.status == GoalStatus.pending)
        .toList();
  }

  static List<Goal> getTodayGoals() {
    final today = DateTime.now();
    return getAllGoals().where((goal) {
      return goal.createdAt.year == today.year &&
          goal.createdAt.month == today.month &&
          goal.createdAt.day == today.day;
    }).toList();
  }

  // Statistics
  static int getTotalCompletedGoals() {
    return getCompletedGoals().length;
  }

  static int getTotalMinutesFocused() {
    return getCompletedGoals()
        .fold(0, (sum, goal) => sum + goal.durationMinutes);
  }

  static int getCurrentStreak() {
    final goals = getAllGoals()
      ..sort((a, b) => b.completedAt?.compareTo(a.completedAt ?? DateTime.now()) ?? 0);

    if (goals.isEmpty) return 0;

    int streak = 0;
    DateTime? lastDate;

    for (var goal in goals) {
      if (goal.completedAt == null) continue;

      if (lastDate == null) {
        lastDate = goal.completedAt;
        streak = 1;
      } else {
        final difference = lastDate.difference(goal.completedAt!).inDays;
        if (difference == 1) {
          streak++;
          lastDate = goal.completedAt;
        } else if (difference > 1) {
          break;
        }
      }
    }

    return streak;
  }

  // Settings
  static Future<void> setSetting(String key, dynamic value) async {
    if (value is String) {
      await _prefs?.setString(key, value);
    } else if (value is int) {
      await _prefs?.setInt(key, value);
    } else if (value is bool) {
      await _prefs?.setBool(key, value);
    } else if (value is double) {
      await _prefs?.setDouble(key, value);
    } else if (value is List<String>) {
      await _prefs?.setStringList(key, value);
    }
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    if (T == String) {
      return (_prefs?.getString(key) ?? defaultValue) as T?;
    } else if (T == int) {
      return (_prefs?.getInt(key) ?? defaultValue) as T?;
    } else if (T == bool) {
      return (_prefs?.getBool(key) ?? defaultValue) as T?;
    } else if (T == double) {
      return (_prefs?.getDouble(key) ?? defaultValue) as T?;
    }
    return defaultValue;
  }

  static List<String> getBlockedApps() {
    return _prefs?.getStringList('blocked_apps') ?? [];
  }

  static Future<void> setBlockedApps(List<String> apps) async {
    await _prefs?.setStringList('blocked_apps', apps);
  }

  // Clear all data
  static Future<void> clearAll() async {
    await _goalsBox?.clear();
    await _prefs?.clear();
  }

  // Close storage
  static Future<void> close() async {
    await _goalsBox?.close();
  }
}
