import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  final _fcm = FirebaseMessaging.instance;

  Future<void> init() async {
    await _fcm.requestPermission();

    // 🔥 Subscribe to alerts topic
    await _fcm.subscribeToTopic("alerts");

    FirebaseMessaging.onMessage.listen((message) {
      print("Notification: ${message.notification?.title}");
    });
  }
}