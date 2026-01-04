import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:medimate/models/reminder.dart';
import 'package:medimate/services/reminderService.dart';
import 'package:medimate/services/notificationService.dart';
import 'package:medimate/screens/add_edit_reminder_screen.dart';
import 'package:medimate/providers/theme_provider.dart';
import 'package:medimate/screens/aboutScreen.dart';
import 'package:medimate/screens/contactScreen.dart';
import 'package:medimate/screens/profileScreen.dart';

class ReminderListScreen extends StatefulWidget {
  const ReminderListScreen({super.key});

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen> {
  List<Reminder> _reminders = [];
  final _service = ReminderService();
  final _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final reminders = await _service.getReminders();
    if (!mounted) return;

    setState(() {
      _reminders = reminders;
    });

    for (var reminder in reminders) {
      if (reminder.time.isAfter(DateTime.now())) {
        await _notificationService.showNotification(
          id: reminder.id.hashCode,
          title: 'Medicine Reminder',
          body: '${reminder.medicineName} - ${reminder.dosage}',
          scheduledTime: reminder.time,
        );
      }
    }
  }

  Future<void> _deleteReminder(String id) async {
    await _service.deleteReminder(id);
    await _notificationService.cancelNotification(id.hashCode);
    if (!mounted) return;
    await _loadReminders();
  }

  void _navigateToAddReminder() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditReminderScreen()),
    );
    if (!mounted) return;
    await _loadReminders();
  }

  void _navigateToEditReminder(Reminder reminder) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditReminderScreen(existingReminder: reminder),
      ),
    );
    if (!mounted) return;
    await _loadReminders();
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat.yMMMd().add_jm().format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    final backgroundColor = isDark ? Colors.grey[900] : const Color(0xFF000080);
    final appBarColor = isDark ? Colors.amber[700] : Colors.amber;
    final fabIconColor = isDark ? Colors.grey[900] : const Color(0xFF000080);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Your Reminders'),
        backgroundColor: appBarColor,
        elevation: 0,
      ),
      drawer: Drawer(
        backgroundColor: backgroundColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: backgroundColor),
              accountName: const Text('MediMate User'),
              accountEmail: const Text(
                'Local Mode Enabled',
                style: TextStyle(color: Colors.white),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.amber,
                child: Icon(Icons.person, color: backgroundColor),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.white),
              title: const Text('Profile', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.white),
              title: const Text('About App', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.contact_mail_outlined, color: Colors.white),
              title: const Text('Contact Us', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ContactScreen()),
                );
              },
            ),
            const Divider(color: Colors.white70),
            SwitchListTile(
              activeColor: Colors.amber,
              title: const Text('Dark Mode', style: TextStyle(color: Colors.white)),
              secondary: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                color: Colors.white,
              ),
              value: isDark,
              onChanged: (_) => themeProvider.toggleTheme(),
            ),
          ],
        ),
      ),
      body: _reminders.isEmpty
          ? Center(
        child: Text(
          'No reminders yet.',
          style: TextStyle(color: isDark ? Colors.white70 : Colors.white),
        ),
      )
          : ListView.builder(
        itemCount: _reminders.length,
        itemBuilder: (context, index) {
          final reminder = _reminders[index];
          return Dismissible(
            key: Key(reminder.id),
            background: Container(
              color: Colors.green,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 20),
              child: const Icon(Icons.edit, color: Colors.white),
            ),
            secondaryBackground: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                _navigateToEditReminder(reminder);
                return false;
              } else {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Reminder'),
                    content: const Text('Are you sure you want to delete this reminder?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await _deleteReminder(reminder.id);
                  return true;
                }
                return false;
              }
            },
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: isDark ? Colors.grey[800] : Colors.white,
              child: ListTile(
                title: Text(
                  reminder.medicineName,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                ),
                subtitle: Text(
                  '${reminder.dosage} at ${_formatDateTime(reminder.time)}',
                  style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                ),
                onTap: () => _navigateToEditReminder(reminder),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: appBarColor,
        onPressed: _navigateToAddReminder,
        child: Icon(Icons.add, color: fabIconColor),
      ),
    );
  }
}
