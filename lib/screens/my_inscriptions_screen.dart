import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/screens/event_detail_screen.dart';
import 'package:intl/intl.dart';

class MyInscriptionsScreen extends StatefulWidget {
  const MyInscriptionsScreen({super.key});

  @override
  State<MyInscriptionsScreen> createState() => _MyInscriptionsScreenState();
}

class _MyInscriptionsScreenState extends State<MyInscriptionsScreen> {
  final DataService _dataService = DataService();

  // Widget de carte style Figma adapté au mode sombre
  Widget _buildFigmaEventCard(Evenement event, BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => EventDetailScreen(event: event)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05), // Fond de carte semi-transparent sombre
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white10), // Bordure subtile
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image avec bouton favoris
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: Image.network(
                    event.imageUrl ?? '',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 180, 
                      color: Colors.white10, 
                      child: const Icon(Icons.image, color: Colors.white24),
                    ),
                  ),
                ),
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite, color: Colors.red, size: 20),
                  ),
                ),
              ],
            ),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.titre,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // Texte blanc
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Date et Lieu
                  Row(
                    children: [
                      const Icon(Icons.calendar_month, size: 16, color: Color(0xFFFF9900)),
                      const SizedBox(width: 5),
                      Text(
                        DateFormat('dd MMM, yyyy').format(event.date),
                        style: const TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      const SizedBox(width: 15),
                      const Icon(Icons.location_on, size: 16, color: Color(0xFFFF9900)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          event.lieu,
                          style: const TextStyle(color: Colors.white54, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Footer (Membres + Bouton)
                  Row(
                    children: [
                      _buildStackedAvatars(),
                      const SizedBox(width: 8),
                      const Text(
                        "Participants", 
                        style: TextStyle(fontSize: 12, color: Colors.white38),
                      ),
                      const Spacer(),
                      // Bouton Details
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9900), // Orange pour contraster le noir
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          elevation: 0,
                        ),
                        child: const Text(
                          "DETAILS", 
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Petit widget pour les avatars empilés
  Widget _buildStackedAvatars() {
    return SizedBox(
      width: 50,
      height: 25,
      child: Stack(
        children: [
          CircleAvatar(radius: 12, backgroundColor: Colors.blueGrey[800]),
          Positioned(left: 15, child: CircleAvatar(radius: 12, backgroundColor: Colors.orange[200])),
          Positioned(
            left: 28, 
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Color(0xFFFF9900), shape: BoxShape.circle),
              child: const Text("+5", style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111E), // Ton fond sombre Ynov/Figma
      appBar: AppBar(
        title: const Text('Mes Inscriptions', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent, // AppBar transparente
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Evenement>>(
        stream: _dataService.getMesInscriptionsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF9900)));
          }

          if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
          }

          if (snapshot.hasData) {
            final evenements = snapshot.data!;

            if (evenements.isEmpty) {
              return const Center(
                child: Text(
                  'Aucune inscription trouvée.', 
                  style: TextStyle(color: Colors.white54, fontSize: 16),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              itemCount: evenements.length,
              itemBuilder: (context, index) {
                return _buildFigmaEventCard(evenements[index], context);
              },
            );
          }
          return const Center(child: Text('Aucune donnée.', style: TextStyle(color: Colors.white)));
        },
      ),
    );
  }
}