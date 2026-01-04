class Reminder {
  final String id;
  final String medicineName;
  final String dosage;
  final DateTime time;

  Reminder({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.time,
  });

  // Convert Reminder to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineName': medicineName,
      'dosage': dosage,
      'time': time.toIso8601String(),
    };
  }

  // Create Reminder from Map
  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'],
      medicineName: map['medicineName'],
      dosage: map['dosage'],
      time: DateTime.parse(map['time']),
    );
  }
}
