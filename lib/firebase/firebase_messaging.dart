import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:woo_english/app/app_controller/app_controller.dart';

import '../app/modules/home/views/home_view.dart';
import '../app/routes/app_pages.dart';
import '../main.dart';



Future<void>handleBackgroundMessage(RemoteMessage message)async{
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Payload: ${message.data}');

  if(message == null)return;







}
class  FirebaseApi {

  final _firebaseMessaging = FirebaseMessaging.instance;

  final _androidChannel = const AndroidNotificationChannel(
      "high_importance_channel", "High Importance Notification",
      description: "This is Woo English Notification",
      importance: Importance.defaultImportance);
  final _locatNotifications = FlutterLocalNotificationsPlugin();


  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();
    final fCMToken = await _firebaseMessaging.getToken();
   // print('fmctoken $fCMToken');
    initNotifications();
    initLocalNotifications();

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  }

  void handleMessage(RemoteMessage? message) {
    if (message == null) return;


    navigatorKey.currentState?.pushNamed(
      Routes.HOME,
      arguments: message,

    );
  }

  Future initLocalNotifications()async{
    // const iOS = IOSInitializationSettings();
    const android = AndroidInitializationSettings("ic_launcher");
    const settings = InitializationSettings(
      android: android,
      //  iOS: iOS
    );
    await _locatNotifications.initialize(settings, onDidReceiveNotificationResponse: (payload){
      final message = RemoteMessage.fromMap(jsonDecode(payload as String));

      handleMessage(message);
    });
    final platform = _locatNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await platform?.createNotificationChannel(_androidChannel);

  }

  Future initPushNotification() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true
    );
    FirebaseMessaging.instance.getInitialMessage().then((handleMessage));
    FirebaseMessaging.onMessageOpenedApp.listen((handleMessage));
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;

      _locatNotifications.show(notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            icon: '@drawable/ic_launcher',


          ),

        ),
        payload: jsonEncode(message.toMap()),
      );

    });
  }
}

