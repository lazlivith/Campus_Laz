import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Module 3 : Récupération de l'utilisateur connecté
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? "Non connecté";
    final uid = user?.uid ?? "Inconnu";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              child: Icon(Icons.person, size: 80),
            ),
            const SizedBox(height: 20),
            Text(
              email.split('@')[0], // Affiche la partie avant @ comme pseudo temporaire
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.email, color: Colors.grey),
                const SizedBox(width: 8),
                Text(email, style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 10),
            Chip(
              label: Text('UID: ${uid.substring(0, 5)}...'),
            ),
            const SizedBox(height: 40),
            // Bouton de déconnexion
            ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                // Le StreamBuilder dans main.dart redirigera vers Login
              },
              icon: const Icon(Icons.logout),
              label: const Text("Se déconnecter"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}