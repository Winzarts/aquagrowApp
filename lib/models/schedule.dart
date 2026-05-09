class IrrigationSchedule {
  final String id;
  final String name;
  final int hour;
  final int minute;
  final bool isActive;
  final int durationSeconds;

  IrrigationSchedule({
    required this.id,
    required this.name,
    required this.hour,
    required this.minute,
    this.isActive = true,
    this.durationSeconds = 30,
  });

  factory IrrigationSchedule.fromMap(String id, Map<dynamic, dynamic> map) {
    return IrrigationSchedule(
      id: id,
      name: map['name'] ?? 'Jadwal Baru',
      hour: map['hour'] ?? 8,
      minute: map['minute'] ?? 0,
      isActive: map['isActive'] ?? true,
      durationSeconds: map['durationSeconds'] ?? 30,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'hour': hour,
      'minute': minute,
      'isActive': isActive,
      'durationSeconds': durationSeconds,
    };
  }

  String get timeString {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
