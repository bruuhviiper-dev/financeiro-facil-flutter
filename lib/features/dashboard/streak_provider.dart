import 'package:flutter/material.dart';
import '../../shared/services/streak_service.dart';

class StreakProvider extends ChangeNotifier {
  int _days = 0;
  int get days => _days;

  Future<void> init() async {
    _days = await StreakService.getAndUpdateStreak();
    notifyListeners();
  }
}
