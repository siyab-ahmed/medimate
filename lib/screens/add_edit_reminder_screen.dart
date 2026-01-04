import 'package:flutter/material.dart';
import 'package:medimate/models/reminder.dart';
import 'package:medimate/services/reminderService.dart';
import 'package:medimate/services/notificationService.dart';
import 'package:uuid/uuid.dart';

class AddEditReminderScreen extends StatefulWidget {
  final Reminder? existingReminder;

  const AddEditReminderScreen({super.key, this.existingReminder});

  @override
  State<AddEditReminderScreen> createState() => _AddEditReminderScreenState();
}

class _AddEditReminderScreenState extends State<AddEditReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medicineController = TextEditingController();
  final _dosageController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool get isEditing => widget.existingReminder != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final reminder = widget.existingReminder!;
      _medicineController.text = reminder.medicineName;
      _dosageController.text = reminder.dosage;
      _selectedDate = DateTime(reminder.time.year, reminder.time.month, reminder.time.day);
      _selectedTime = TimeOfDay.fromDateTime(reminder.time);
    } else {
      _selectedDate = DateTime.now();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        // Apply dark theme to date picker
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.amber,
              onPrimary: Color(0xFF000080),
              surface: Color(0xFF000080),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF000080),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        // Apply dark theme to time picker
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.amber,
              onPrimary: Color(0xFF000080),
              surface: Color(0xFF000080),
              onSurface: Colors.white,
            ),
            timePickerTheme: const TimePickerThemeData(
              dialHandColor: Colors.amber,
            ),
            dialogBackgroundColor: const Color(0xFF000080),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  Future<bool?> _showConfirmationDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF000080),
        title: Text(
          isEditing ? 'Confirm Update' : 'Confirm Add',
          style: const TextStyle(color: Colors.amber),
        ),
        content: Text(
          isEditing ? 'Do you want to update this reminder?' : 'Do you want to add this reminder?',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.amber)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: const Color(0xFF000080),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null || _selectedTime == null) return;

    final confirmed = await _showConfirmationDialog();
    if (confirmed != true) return;

    final reminderDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final reminder = Reminder(
      id: isEditing ? widget.existingReminder!.id : const Uuid().v4(),
      medicineName: _medicineController.text.trim(),
      dosage: _dosageController.text.trim(),
      time: reminderDateTime,
    );

    final service = ReminderService();
    final notificationService = NotificationService();

    if (isEditing) {
      await service.updateReminder(reminder);
      await notificationService.cancelNotification(reminder.id.hashCode);
    } else {
      await service.addReminder(reminder);
    }

    await notificationService.showNotification(
      id: reminder.id.hashCode,
      title: 'Medicine Reminder',
      body: '${reminder.medicineName} - ${reminder.dosage}',
      scheduledTime: reminder.time,
    );

    if (context.mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _medicineController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final dateText = _selectedDate == null
        ? 'No date selected'
        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';

    final timeText = _selectedTime == null ? 'No time selected' : _selectedTime!.format(context);

    return Scaffold(
      backgroundColor: const Color(0xFF000080), // Navy Blue background
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(
          isEditing ? 'Edit Reminder' : 'Add Reminder',
          style: const TextStyle(color: Color(0xFF000080)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF000080)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                color: Colors.white,
                elevation: 4,
                shadowColor: Colors.amber.withOpacity(0.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: TextFormField(
                    controller: _medicineController,
                    decoration: const InputDecoration(
                      labelText: 'Medicine Name',
                      border: InputBorder.none,
                    ),
                    validator: (value) => value!.isEmpty ? 'Enter medicine name' : null,
                  ),
                ),
              ),
              Card(
                color: Colors.white,
                elevation: 4,
                shadowColor: Colors.amber.withOpacity(0.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: TextFormField(
                    controller: _dosageController,
                    decoration: const InputDecoration(
                      labelText: 'Dosage',
                      border: InputBorder.none,
                    ),
                    validator: (value) => value!.isEmpty ? 'Enter dosage' : null,
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Reminder Date: $dateText',
                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
                ),
                trailing: TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today, color: Colors.amber),
                  label: const Text('Pick Date', style: TextStyle(color: Colors.amber)),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Reminder Time: $timeText',
                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
                ),
                trailing: TextButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time, color: Colors.amber),
                  label: const Text('Pick Time', style: TextStyle(color: Colors.amber)),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(isEditing ? Icons.save : Icons.add, color: const Color(0xFF000080)),
                  label: Text(
                    isEditing ? 'Update Reminder' : 'Add Reminder',
                    style: const TextStyle(color: Color(0xFF000080)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveReminder,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}