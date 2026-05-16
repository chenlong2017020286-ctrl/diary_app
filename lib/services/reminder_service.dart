import 'package:shared_preferences/shared_preferences.dart';

class ReminderService {
  ReminderService._();

  static final ReminderService _instance = ReminderService._();
  static ReminderService get instance => _instance;

  static const _enabledKey = 'reminder_enabled';
  static const _timesKey = 'reminder_times';

  Future<bool> get isEnabled async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  Future<List<String>> get reminderTimes async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_timesKey);
    if (raw == null || raw.isEmpty) {
      return ['21:00'];
    }
    return raw;
  }

  Future<void> setReminderTimes(List<String> times) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_timesKey, times);
  }

  Future<void> addReminderTime(String time) async {
    final times = await reminderTimes;
    if (!times.contains(time)) {
      times.add(time);
      times.sort();
      await setReminderTimes(times);
    }
  }

  Future<void> removeReminderTime(String time) async {
    final times = await reminderTimes;
    times.remove(time);
    await setReminderTimes(times);
  }
}
