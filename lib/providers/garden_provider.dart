import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/sensor_data.dart';
import '../models/schedule.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class GardenProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final NotificationService _notificationService = NotificationService();

  SensorData? _currentSensorData;
  bool _manualPumpControl = false;
  List<IrrigationSchedule> _schedules = [];
  
  Timer? _scheduleTimer;

  SensorData? get currentSensorData => _currentSensorData;
  bool get manualPumpControl => _manualPumpControl;
  List<IrrigationSchedule> get schedules => _schedules;

  GardenProvider() {
    _init();
  }

  void _init() {
    _notificationService.init();

    // Listen to sensors
    _firebaseService.getSensorDataStream().listen((data) {
      _currentSensorData = data;
      _checkMoistureThreshold(data);
      notifyListeners();
    });

    // Listen to pump control
    _firebaseService.getPumpControlStream().listen((state) {
      _manualPumpControl = state;
      notifyListeners();
    });

    // Listen to schedules
    _firebaseService.getSchedulesStream().listen((list) {
      _schedules = list;
      notifyListeners();
    });

    // Start schedule checker
    _scheduleTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkSchedules();
    });
  }

  void _checkMoistureThreshold(SensorData data) {
    if (data.soilMoisture < 40 && data.soilMoisture > 0) {
      _notificationService.showNotification(
        id: 1,
        title: 'Tanaman Kering!',
        body: 'Kelembaban tanah saat ini ${data.soilMoisture}%. Segera lakukan penyiraman.',
      );
    }
  }

  void _checkSchedules() {
    final now = DateTime.now();
    for (var schedule in _schedules) {
      if (schedule.isActive && 
          schedule.hour == now.hour && 
          schedule.minute == now.minute) {
        togglePump(true);
        // Auto turn off after duration
        Future.delayed(Duration(seconds: schedule.durationSeconds), () {
          togglePump(false);
        });
      }
    }
  }

  Future<void> togglePump(bool isOn) async {
    await _firebaseService.setPumpState(isOn);
  }

  Future<void> addSchedule(IrrigationSchedule schedule) async {
    await _firebaseService.addSchedule(schedule);
  }

  Future<void> updateSchedule(IrrigationSchedule schedule) async {
    await _firebaseService.updateSchedule(schedule);
  }

  Future<void> deleteSchedule(String id) async {
    await _firebaseService.deleteSchedule(id);
  }

  @override
  void dispose() {
    _scheduleTimer?.cancel();
    super.dispose();
  }
}
