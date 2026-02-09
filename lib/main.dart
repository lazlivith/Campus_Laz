import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:campus_life/screens/home_screen.dart';
import 'package:campus_life/screens/login_screen.dart';
import 'package:campus_life/services/notification_service.dart';
import 'package:campus_life/screens/entry_flow.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Optionnel: afficher une notification locale si besoin
  await NotificationService().showLocal(
    message.notification?.title,
    message.notification?.body,
  );
}

// Chapitre 1.2 : Point d'Entrée
// La fonction main() est la porte d'entrée obligatoire.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    // Module 4 : Initialisation du service de notifications
    await NotificationService().init();
  } catch (e) {
    print('Erreur lors de l\'initialisation Firebase: $e');
  }
  
  runApp(const CampusApp());
}

class CampusApp extends StatelessWidget {
  const CampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Life',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Module 3 : Protection des routes
      // On écoute l'état de l'authentification
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Si l'utilisateur est connecté, on affiche l'Accueil
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // Sinon, on affiche l'entrée (Splash -> Entry)
          return const EntryFlow();
        },
      ),
    );
  }
}
