import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  StreakService._();

  static const _keyLastActive = 'streak_last_active';
  static const _keyCount = 'streak_count';

  /// Atualiza o streak do dia e retorna o valor atual.
  static Future<int> getAndUpdateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateKey(DateTime.now());
    final lastActive = prefs.getString(_keyLastActive);

    if (lastActive == null) {
      await prefs.setString(_keyLastActive, today);
      await prefs.setInt(_keyCount, 1);
      return 1;
    }

    if (lastActive == today) {
      return prefs.getInt(_keyCount) ?? 1;
    }

    final yesterday = _dateKey(DateTime.now().subtract(const Duration(days: 1)));
    final newCount = lastActive == yesterday
        ? (prefs.getInt(_keyCount) ?? 0) + 1
        : 1; // streak quebrado

    await prefs.setString(_keyLastActive, today);
    await prefs.setInt(_keyCount, newCount);
    return newCount;
  }

  static String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}
