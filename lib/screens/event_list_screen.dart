import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/screens/event_detail_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  // Chapitre 8.1 : Future
  // On stocke le Future dans une variable pour ne pas le relancer à chaque build
  late Future<List<Evenement>> _evenementsFuture;

  @override
  void initState() {
    super.initState();
    // Initialisation de l'appel asynchrone via le service
    _evenementsFuture = DataService().getEvenements();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Événements Campus'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // Chapitre 8.1 : FutureBuilder
      // Ce widget écoute le Future et se reconstruit selon son état
      body: FutureBuilder<List<Evenement>>(
        future: _evenementsFuture,
        builder: (context, snapshot) {
          // 1. État de chargement (Waiting)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. État d'erreur
          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur de chargement : ${snapshot.error}'),
            );
          }

          // 3. État de succès (Has Data)
          if (snapshot.hasData) {
            final evenements = snapshot.data!;

            // Chapitre 4.1 : Gestion du cas liste vide
            if (evenements.isEmpty) {
              return const Center(child: Text('Aucun événement prévu.'));
            }

            // Chapitre 7.1 : ListView.builder
            // Optimisé pour les listes dynamiques
            return ListView.builder(
              itemCount: evenements.length,
              itemBuilder: (context, index) {
                final event = evenements[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EventDetailScreen(event: event)),
                      );
                    },
                    leading: CircleAvatar(
                      child: Text(event.titre[0].toUpperCase()),
                    ),
                    title: Text(event.titre),
                    subtitle: Text('${event.date.day}/${event.date.month} - ${event.lieu}'),
                    trailing: Text(
                      event.prix > 0 ? '${event.prix} €' : 'Gratuit',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ),
                );
              },
            );
          }

          return const Center(child: Text('Aucune donnée.'));
        },
      ),
    );
  }
}