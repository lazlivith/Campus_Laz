import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';

class EventDetailScreen extends StatefulWidget {
  final Evenement event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  // Clé globale pour identifier le formulaire et déclencher la validation
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs pour récupérer les valeurs des champs
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    // Toujours disposer les contrôleurs pour libérer la mémoire
    _nomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _inscrire() {
    // Validation du formulaire (Module Interaction Utilisateur)
    if (_formKey.currentState!.validate()) {
      // Simulation d'une inscription réussie
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Inscription validée pour ${widget.event.titre} !'),
          backgroundColor: Colors.green,
        ),
      );
      // Ici, on pourrait appeler un service pour envoyer les données au backend
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    return Scaffold(
      appBar: AppBar(
        title: Text(event.titre),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Section Détails ---
            Text(event.titre, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Text('${event.date.day}/${event.date.month}/${event.date.year}'),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.location_on, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Text(event.lieu),
              ],
            ),
            const SizedBox(height: 20),
            const Text("À propos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(event.description ?? "Aucune description fournie."),
            
            const Divider(height: 40),

            // --- Section Formulaire (Interaction Utilisateur) ---
            const Text("Inscription", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(
                      labelText: 'Nom complet',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre nom';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email étudiant',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre email';
                      }
                      if (!value.contains('@')) {
                        return 'Email invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _inscrire,
                      child: const Text("Je m'inscris"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}