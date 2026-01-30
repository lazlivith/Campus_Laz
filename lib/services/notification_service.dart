import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Module 4 : Initialisation des notifications
  Future<void> init() async {
    // 1. Demander la permission (Critique pour iOS et Android 13+)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print('Permission Notifications : ACCORDÉE');
      }

      // 2. Récupérer le token FCM (Utile pour tester l'envoi depuis la console Firebase)
      String? token = await _messaging.getToken();
      if (kDebugMode) {
        print('FCM Token: $token');
      }

      // 3. Écouter les messages au premier plan (Foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (kDebugMode) {
          print('Message reçu en premier plan: ${message.notification?.title}');
        }
        // Note : Sur Android, les notifications s'affichent automatiquement en arrière-plan.
        // En premier plan, on pourrait ajouter ici une logique pour afficher une SnackBar ou une alerte locale.
      });
    } else {
      print('Permission Notifications : REFUSÉE');
    }
  }
}