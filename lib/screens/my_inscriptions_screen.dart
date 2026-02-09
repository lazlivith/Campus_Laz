import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/screens/event_detail_screen.dart';

// Chapitre 7 : Écran listant les inscriptions de l'utilisateur
class MyInscriptionsScreen extends StatefulWidget {
  const MyInscriptionsScreen({super.key});

  @override
  State<MyInscriptionsScreen> createState() => _MyInscriptionsScreenState();
}

class _MyInscriptionsScreenState extends State<MyInscriptionsScreen> {
  // Chapitre 8.1 : Future pour stocker le résultat de l'appel asynchrone
  late Future<List<Evenement>> _inscriptionsFuture;
  final DataService _dataService = DataService();

  @override
  void initState() {
    super.initState();
    _loadInscriptions();
  }

  // Méthode pour charger les inscriptions
  void _loadInscriptions() {
    setState(() {
      _inscriptionsFuture = _dataService.getMesInscriptions();
    });
  }

  Widget _buildEventCard(Evenement event, BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EventDetailScreen(event: event)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Positioned.fill(
              child: event.imageUrl != null && event.imageUrl!.isNotEmpty
                  ? Image.network(
                      event.imageUrl!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.grey.shade300,
                      child: Center(
                        child: Text(
                          event.titre.isNotEmpty ? event.titre[0] : '?',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.35),
                      Colors.black.withOpacity(0.6),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: Text(
                event.titre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      // Chapitre 8.1 : FutureBuilder pour gérer l'état de la requête asynchrone
      body: FutureBuilder<List<Evenement>>(
        future: _inscriptionsFuture,
        builder: (context, snapshot) {
          // État de chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // État d'erreur
          if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          }

          // État de succès
          if (snapshot.hasData) {
            final evenements = snapshot.data!;

            // Chapitre 4.1 : Condition pour vérifier si la liste est vide
            if (evenements.isEmpty) {
              return const Center(
                child: Text(
                  'Vous n\'êtes inscrit à aucun événement.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            // Affichage en grille (style image)
            return Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                itemCount: evenements.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final event = evenements[index];
                  return _buildEventCard(event, context);
                },
              ),
            );
          }
          return const Center(child: Text('Aucune inscription à afficher.'));
        },
      ),
    );
  }
}