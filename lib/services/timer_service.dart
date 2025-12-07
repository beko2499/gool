import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/goal.dart';
import 'storage_service.dart';

class TimerService extends ChangeNotifier {
  Timer? _timer;
  Goal? _currentGoal;
  int _elapsedSeconds = 0;

  Goal? get currentGoal => _currentGoal;
  int get elapsedSeconds => _elapsedSeconds;
  int get remainingSeconds =>
      (_currentGoal?.durationMinutes ?? 0) * 60 - _elapsedSeconds;
  bool get isRunning => _timer != null && _timer!.isActive;
  double get progress => _currentGoal != null
      ? (_elapsedSeconds / (_currentGoal!.durationMinutes * 60)).clamp(0.0, 1.0)
      : 0.0;

  // Start Timer
  void startTimer(Goal goal) {
    if (_timer != null && _timer!.isActive) {
      stopTimer();
    }

    _currentGoal = goal;
    _elapsedSeconds = goal.elapsedSeconds;

    // Mark goal as started
    if (goal.startedAt == null) {
      goal.start();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsedSeconds++;
      _currentGoal?.updateProgress(_elapsedSeconds);

      notifyListeners();

      // Check if goal is completed
      if (_elapsedSeconds >= (_currentGoal?.durationMinutes ?? 0) * 60) {
        _onTimerComplete();
      }
    });

    notifyListeners();
  }

  // Pause Timer
  void pauseTimer() {
    _timer?.cancel();
    _currentGoal?.pause();
    notifyListeners();
  }

  // Resume Timer
  void resumeTimer() {
    if (_currentGoal != null) {
      _currentGoal?.resume();
      startTimer(_currentGoal!);
    }
  }

  // Stop Timer
  void stopTimer() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  // Fail Goal
  void failGoal() {
    _currentGoal?.fail();
    stopTimer();
    _resetTimer();
  }

  // Complete Goal
  void completeGoal() {
    _currentGoal?.complete();
    _onTimerComplete();
  }

  // Timer Complete Callback
  void _onTimerComplete() {
    stopTimer();
    notifyListeners();
  }

  // Reset Timer
  void _resetTimer() {
    _elapsedSeconds = 0;
    _currentGoal = null;
    notifyListeners();
  }

  // Format Time
  String formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
