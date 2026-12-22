import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:firebase_messaging/firebase_messaging.dart'
    show AuthorizationStatus;
import 'package:flutter/foundation.dart';
import 'package:haditv/core/service/firebase/firebase_notification_service.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  Future<void> initialize() async {
    // This project bundles Firebase configuration and a notification topic
    // for Android only.
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await Firebase.initializeApp();
      final notifications = FirebaseNotificationService.instance;
      final settings = await notifications.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        await notifications.subscribeToTopic();
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'Hadi TV notifications',
          context: ErrorDescription('starting optional notifications'),
        ),
      );
    }
  }
}
