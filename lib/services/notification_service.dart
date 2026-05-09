import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  // =========================
  // INIT
  // =========================
  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings settings =
        InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(
      settings,
    );
  }

  // =========================
  // SIMPLE NOTIFICATION
  // =========================
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'aquagrow_channel',
      'AquaGrow Notifications',
      channelDescription:
          'Notifikasi monitoring tanaman',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const NotificationDetails details =
        NotificationDetails(
      android: androidDetails,
    );

    await notifications.show(
      id,
      title,
      body,
      details,
    );
  }

  // =========================
  // SOIL DRY ALERT
  // =========================
  Future<void> showDrySoilAlert(
    double moisture,
  ) async {
    await showNotification(
      id: 1,
      title: 'Tanah Kering 🌱',
      body:
          'Kelembapan tanah tinggal $moisture%',
    );
  }

  // =========================
  // PUMP ACTIVE ALERT
  // =========================
  Future<void> showPumpNotification() async {
    await showNotification(
      id: 2,
      title: 'Pompa Aktif 🚿',
      body:
          'Tanaman sedang disiram',
    );
  }

  // =========================
  // WIFI DISCONNECTED
  // =========================
  Future<void> showWifiDisconnected() async {
    await showNotification(
      id: 3,
      title: 'ESP32 Offline 📡',
      body:
          'Perangkat tidak terhubung ke WiFi',
    );
  }

  // =========================
  // SENSOR ERROR
  // =========================
  Future<void> showSensorError() async {
    await showNotification(
      id: 4,
      title: 'Sensor Bermasalah ⚠️',
      body:
          'Periksa sensor tanaman',
    );
  }
}