import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/schedule.dart';
import '../models/sensor_data.dart';

class FirebaseService {
  static const String _baseUrl =
      'https://device-streaming-3d58e2f3-default-rtdb.asia-southeast1.firebasedatabase.app';

  // =========================
  // SENSOR STREAM
  // =========================
  Stream<SensorData> getSensorDataStream() async* {
    while (true) {
      try {
        final response = await http.get(
          Uri.parse('$_baseUrl/sensors.json'),
        );

        if (response.statusCode == 200 &&
            response.body.isNotEmpty &&
            response.body != 'null') {
          final data = json.decode(response.body);

          yield SensorData.fromMap(data);
        }
      } catch (e) {
        print('Sensor stream error: $e');
      }

      await Future.delayed(
        const Duration(seconds: 2),
      );
    }
  }

  // =========================
  // PUMP CONTROL
  // =========================
  Future<bool> setPumpState(bool isOn) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/control/pump.json'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(isOn),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Set pump error: $e');
      return false;
    }
  }

  // =========================
  // PUMP STREAM
  // =========================
  Stream<bool> getPumpControlStream() async* {
    while (true) {
      try {
        final response = await http.get(
          Uri.parse('$_baseUrl/control/pump.json'),
        );

        if (response.statusCode == 200 &&
            response.body.isNotEmpty &&
            response.body != 'null') {
          yield json.decode(response.body) as bool;
        } else {
          yield false;
        }
      } catch (e) {
        print('Pump stream error: $e');
        yield false;
      }

      await Future.delayed(
        const Duration(seconds: 2),
      );
    }
  }

  // =========================
  // SCHEDULE STREAM
  // =========================
  Stream<List<IrrigationSchedule>> getSchedulesStream() async* {
    while (true) {
      try {
        final response = await http.get(
          Uri.parse('$_baseUrl/schedules.json'),
        );

        if (response.statusCode == 200 &&
            response.body.isNotEmpty &&
            response.body != 'null') {
          final data =
              json.decode(response.body) as Map<String, dynamic>;

          final schedules = data.entries.map((entry) {
            return IrrigationSchedule.fromMap(
              entry.key,
              entry.value,
            );
          }).toList();

          yield schedules;
        } else {
          yield [];
        }
      } catch (e) {
        print('Schedule stream error: $e');
        yield [];
      }

      await Future.delayed(
        const Duration(seconds: 5),
      );
    }
  }

  // =========================
  // ADD SCHEDULE
  // =========================
  Future<bool> addSchedule(
    IrrigationSchedule schedule,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/schedules.json'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(
          schedule.toMap(),
        ),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Add schedule error: $e');
      return false;
    }
  }

  // =========================
  // UPDATE SCHEDULE
  // =========================
  Future<bool> updateSchedule(
    IrrigationSchedule schedule,
  ) async {
    try {
      final response = await http.patch(
        Uri.parse(
          '$_baseUrl/schedules/${schedule.id}.json',
        ),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(
          schedule.toMap(),
        ),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Update schedule error: $e');
      return false;
    }
  }

  // =========================
  // DELETE SCHEDULE
  // =========================
  Future<bool> deleteSchedule(String id) async {
    try {
      final response = await http.delete(
        Uri.parse(
          '$_baseUrl/schedules/$id.json',
        ),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Delete schedule error: $e');
      return false;
    }
  }
}