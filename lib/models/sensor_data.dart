class SensorData {
  final double soilMoisture;
  final String soilCondition;
  final int temperature;
  final int humidity;
  final bool pumpState;
  final DateTime timestamp;

  SensorData({
    required this.soilMoisture,
    required this.soilCondition,
    required this.temperature,
    required this.humidity,
    required this.pumpState,
    required this.timestamp,
  });

  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      soilMoisture: (map['soil_moisture'] ?? 0.0).toDouble(),
      soilCondition: map['soil_condition'] ?? 'Unknown',
      temperature: (map['temperature'] ?? 0).toInt(),
      humidity: (map['humidity'] ?? 0).toInt(),
      pumpState: map['pump_state'] ?? false,
      timestamp: DateTime.fromMillisecondsSinceEpoch((map['timestamp'] ?? 0) * 1000),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'soil_moisture': soilMoisture,
      'soil_condition': soilCondition,
      'temperature': temperature,
      'humidity': humidity,
      'pump_state': pumpState,
      'timestamp': timestamp.millisecondsSinceEpoch ~/ 1000,
    };
  }
}
