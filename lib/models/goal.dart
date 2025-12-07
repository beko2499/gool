import 'package:hive/hive.dart';

part 'goal.g.dart';

@HiveType(typeId: 0)
class Goal extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  int durationMinutes;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime? startedAt;

  @HiveField(6)
  DateTime? completedAt;

  @HiveField(7)
  GoalStatus status;

  @HiveField(8)
  List<String> blockedApps;

  @HiveField(9)
  GoalCategory category;

  @HiveField(10)
  int elapsedSeconds;

  @HiveField(11)
  bool isVerified;

  Goal({
    required this.id,
    required this.title,
    this.description = '',
    required this.durationMinutes,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.status = GoalStatus.pending,
    this.blockedApps = const [],
    this.category = GoalCategory.study,
    this.elapsedSeconds = 0,
    this.isVerified = false,
  });

  // Getters
  double get progress => durationMinutes > 0
      ? (elapsedSeconds / (durationMinutes * 60)).clamp(0.0, 1.0)
      : 0.0;

  int get remainingSeconds => (durationMinutes * 60) - elapsedSeconds;

  bool get isActive => status == GoalStatus.active;
  bool get isCompleted => status == GoalStatus.completed;
  bool get isPending => status == GoalStatus.pending;
  bool get isFailed => status == GoalStatus.failed;

  // Methods
  void start() {
    startedAt = DateTime.now();
    status = GoalStatus.active;
    save();
  }

  void complete() {
    completedAt = DateTime.now();
    status = GoalStatus.completed;
    isVerified = true;
    save();
  }

  void fail() {
    status = GoalStatus.failed;
    save();
  }

  void updateProgress(int seconds) {
    elapsedSeconds = seconds;
    save();
  }

  void pause() {
    status = GoalStatus.paused;
    save();
  }

  void resume() {
    status = GoalStatus.active;
    save();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'durationMinutes': durationMinutes,
      'createdAt': createdAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'status': status.index,
      'blockedApps': blockedApps,
      'category': category.index,
      'elapsedSeconds': elapsedSeconds,
      'isVerified': isVerified,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      durationMinutes: json['durationMinutes'],
      createdAt: DateTime.parse(json['createdAt']),
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      status: GoalStatus.values[json['status']],
      blockedApps: List<String>.from(json['blockedApps'] ?? []),
      category: GoalCategory.values[json['category'] ?? 0],
      elapsedSeconds: json['elapsedSeconds'] ?? 0,
      isVerified: json['isVerified'] ?? false,
    );
  }
}

@HiveType(typeId: 1)
enum GoalStatus {
  @HiveField(0)
  pending,

  @HiveField(1)
  active,

  @HiveField(2)
  paused,

  @HiveField(3)
  completed,

  @HiveField(4)
  failed,
}

@HiveType(typeId: 2)
enum GoalCategory {
  @HiveField(0)
  study,

  @HiveField(1)
  work,

  @HiveField(2)
  exercise,

  @HiveField(3)
  reading,

  @HiveField(4)
  meditation,

  @HiveField(5)
  creative,

  @HiveField(6)
  other,
}

extension GoalCategoryExtension on GoalCategory {
  String get arabicName {
    switch (this) {
      case GoalCategory.study:
        return 'دراسة';
      case GoalCategory.work:
        return 'عمل';
      case GoalCategory.exercise:
        return 'رياضة';
      case GoalCategory.reading:
        return 'قراءة';
      case GoalCategory.meditation:
        return 'تأمل';
      case GoalCategory.creative:
        return 'إبداع';
      case GoalCategory.other:
        return 'أخرى';
    }
  }

  String get icon {
    switch (this) {
      case GoalCategory.study:
        return '📚';
      case GoalCategory.work:
        return '💼';
      case GoalCategory.exercise:
        return '💪';
      case GoalCategory.reading:
        return '📖';
      case GoalCategory.meditation:
        return '🧘';
      case GoalCategory.creative:
        return '🎨';
      case GoalCategory.other:
        return '🎯';
    }
  }
}
