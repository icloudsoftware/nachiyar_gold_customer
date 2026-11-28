import 'package:customer_gold_app/helper/logger.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class NotificationHandler {
  static Future<void> initialize() async {
    // Initialize local notifications
    const AndroidInitializationSettings androidInitialize =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iOSInitialize =
        DarwinInitializationSettings();
    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);

    FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage? message) {
      if (message?.notification != null) {
        showTextNotification(
          title: message!.notification!.title,
          body: message.notification!.body,
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.notification != null) {
        showTextNotification(
          title: message.notification!.title,
          body: message.notification!.body,
        );
        // Example of navigating to NotificationScreen
        // Get.to(() => NotificationScreen());
      }
    });
  }

  static Future<void> showTextNotification({
    required String? title,
    required String? body,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'dharshana_id',
          'dharshana_channel',
          channelDescription: 'channerl_desc',
          playSound: true,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails(),
    );

    await _flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      platformChannelSpecifics,
    );
  }
}

Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  logger.d(
    'onBackground: ${message.notification?.title}/${message.notification?.body}/${message.notification?.titleLocKey}',
  );
}
