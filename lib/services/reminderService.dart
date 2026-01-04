import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:medimate/models/reminder.dart';
import 'package:medimate/services/notificationService.dart';

class ReminderService {
  static const String _storageKey = 'reminders';

  final NotificationService _notificationService = NotificationService();

  Future<List<Reminder>> getReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    if (jsonString == null) return [];

    final List<dynamic> decoded = json.decode(jsonString);
    return decoded.map((e) => Reminder.fromMap(e)).toList();
  }

  Future<void> saveReminders(List<Reminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> reminderList = reminders.map((e) => e.toMap()).toList();
    await prefs.setString(_storageKey, json.encode(reminderList));
  }

  Future<void> addReminder(Reminder reminder) async {
    final reminders = await getReminders();
    reminders.add(reminder);
    await saveReminders(reminders);
  }

  Future<void> deleteReminder(String id) async {
    final reminders = await getReminders();
    reminders.removeWhere((r) => r.id == id);
    await saveReminders(reminders);
    // Cancel notification when deleting reminder
    await _notificationService.cancelNotification(id.hashCode);
  }

  Future<void> updateReminder(Reminder updatedReminder) async {
    final reminders = await getReminders();
    final index = reminders.indexWhere((r) => r.id == updatedReminder.id);
    if (index != -1) {
      reminders[index] = updatedReminder;
      await saveReminders(reminders);
      // Cancel previous notification to avoid duplicates
      await _notificationService.cancelNotification(updatedReminder.id.hashCode);
    }
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
