import 'package:coconet_w/Pages/notifications_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'Services/splash_screen.dart';
import 'Pages/home_page.dart';
import 'Pages/camera_page.dart';
import 'Pages/albums_page.dart';
import 'package:timezone/data/latest.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

 // Initialize timezone data
  tz.initializeTimeZones();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) async {
      if (notificationResponse.payload != null) {
        debugPrint('Notification payload: ${notificationResponse.payload}');
      }
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CocoNet',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashScreen(), 
      routes: {
        '/home': (context) => const HomePage(),
        '/camera': (context) => const CameraPage(),
        '/albums': (context) => const AlbumsPage(),
        '/notifications' : (context) => NotificationsPage(flutterLocalNotificationsPlugin: flutterLocalNotificationsPlugin) 
      },
    );
  }
}
