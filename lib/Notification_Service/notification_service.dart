// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// class NotificationService {
//   static final FlutterLocalNotificationsPlugin _notificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   static Future<void> initialize() async {
//     const AndroidInitializationSettings androidSettings =
//     AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     const InitializationSettings settings =
//     InitializationSettings(android: androidSettings);
//
//     //  FIX 1: use named parameter
//     await _notificationsPlugin.initialize(
//       settings: settings,
//     );
//
//     // Notification channel
//     const AndroidNotificationChannel channel = AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       importance: Importance.max,
//       playSound: true,
//       sound: RawResourceAndroidNotificationSound('notification'),
//     );
//
//     await _notificationsPlugin
//         .resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//   }
//
//   static Future<void> showNotification(RemoteMessage message) async {
//     const AndroidNotificationDetails androidDetails =
//     AndroidNotificationDetails(
//       'high_importance_channel',
//       'High Importance Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//       playSound: true,
//       sound: RawResourceAndroidNotificationSound('notification'),
//     );
//
//     const NotificationDetails details =
//     NotificationDetails(android: androidDetails);
//
//     // ✅ FIX 2: named parameters
//     await _notificationsPlugin.show(
//       id: 0,
//       title: message.notification?.title,
//       body: message.notification?.body,
//       notificationDetails: details,
//     );
//   }
// }