import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/screens/create_event_screen.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventDetailScreen extends StatefulWidget {
  final Evenement event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final DataService _dataService = DataService();
  bool _isLoading = false;

  bool get _isCreator {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && widget.event.creatorId == user.uid;
  }

  Future<void> _inscrire() async {
    try {
      final isNew = await _dataService.sinscrire(widget.event.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isNew ? "Inscription réussie ! 🎉" : "Déjà inscrit à cet événement."),
            backgroundColor: isNew ? Colors.green : Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    return Scaffold(
      backgroundColor: const Color(0xFF11111E),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isCreator)
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Colors.white),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateEventScreen(eventToEdit: event),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Image de fond (Header)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Hero(
              tag: 'event-${event.id}',
              child: Image.network(
                event.imageUrl ?? '',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: Colors.white10),
              ),
            ),
          ),
          
          // 2. Contenu scrollable
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.35),
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFF11111E),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre et Badge Date
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              event.titre,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9900).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              DateFormat('dd MMM').format(event.date),
                              style: const TextStyle(color: Color(0xFFFF9900), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // Infos (Lieu & Heure)
                      _buildInfoRow(Icons.location_on_rounded, event.lieu),
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.access_time_filled_rounded, DateFormat('HH:mm').format(event.date)),
                      
                      const SizedBox(height: 30),
                      const Text(
                        "À propos de l'événement",
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        event.description ?? "Aucune description fournie.",
                        style: const TextStyle(color: Colors.white54, fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 120), // Espace pour le bouton
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // 3. Bouton d'action flottant en bas
          Positioned(
            bottom: 30,
            left: 24,
            right: 24,
            child: StreamBuilder<bool>(
              stream: _dataService.isInscritStream(event.id),
              builder: (context, snapshot) {
                final isInscrit = snapshot.data ?? false;

                return _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF9900)))
                    : ElevatedButton(
                        onPressed: () async {
                          setState(() => _isLoading = true);
                          try {
                            if (isInscrit) {
                              await _dataService.desinscrire(event.id);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Désinscription effectuée"),
                                    backgroundColor: Colors.orange,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } else {
                              await _inscrire();
                            }
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isInscrit ? Colors.redAccent : const Color(0xFFFF9900),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 8,
                          shadowColor: (isInscrit ? Colors.redAccent : const Color(0xFFFF9900)).withOpacity(0.4),
                        ),
                        child: Text(
                          isInscrit ? "SE DÉSINSCRIRE" : "S'INSCRIRE MAINTENANT",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                        ),
                      );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFFFF9900)),
        ),
        const SizedBox(width: 15),
        Text(
          text,
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
      ],
    );
  }
}