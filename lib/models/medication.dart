class Medication {
  final String id;
  final String name;
  final String dosage;
  final String frequency; // e.g. "Once a day", "Twice a day"
  bool isTaken;
  final int? reminderHour; // 24-h format
  final int? reminderMinute;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    this.isTaken = false,
    this.reminderHour,
    this.reminderMinute,
  });

  Medication copyWith({bool? isTaken}) => Medication(
        id: id,
        name: name,
        dosage: dosage,
        frequency: frequency,
        isTaken: isTaken ?? this.isTaken,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      );

  String get reminderLabel {
    if (reminderHour == null) return 'No reminder';
    final h = reminderHour!;
    final m = reminderMinute ?? 0;
    final suffix = h < 12 ? 'AM' : 'PM';
    final hour = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    final min = m.toString().padLeft(2, '0');
    return '$hour:$min $suffix';
  }
}
