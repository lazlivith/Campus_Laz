import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/screens/event_detail_screen.dart';
import 'package:campus_life/screens/create_event_screen.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortMode = 'date';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111E), // Fond Sombre Figma
      body: StreamBuilder<List<Evenement>>(
        stream: _dataService.getEvenementsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF9900)));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun événement 🎓", style: TextStyle(color: Colors.white)));
          }

          final listEvents = snapshot.data!;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('inscription').snapshots(),
            builder: (context, inscSnapshot) {
              final counts = <String, int>{};
              if (inscSnapshot.hasData) {
                for (final doc in inscSnapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final eventId = data['idEvenement'] as String?;
                  if (eventId != null) {
                    counts[eventId] = (counts[eventId] ?? 0) + 1;
                  }
                }
              }

              final filtered = listEvents.where((event) {
                final q = _searchQuery.toLowerCase();
                return event.titre.toLowerCase().contains(q) || event.lieu.toLowerCase().contains(q);
              }).toList();

              if (_sortMode == 'popular') {
                filtered.sort((a, b) => (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0));
              } else {
                filtered.sort((a, b) => a.date.compareTo(b.date));
              }

              final popularEvents = [...filtered]
                ..sort((a, b) => (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0));
              final topPopular = popularEvents.take(5).toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 25),
                  _buildSectionTitle('🔥 Événements Populaires'),
                  const SizedBox(height: 15),
                  _buildPopularSection(topPopular, counts),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionTitle('📅 Tous les événements'),
                      _buildFilterButton(),
                    ],
                  ),
                  const SizedBox(height: 15),
                  ...filtered.map((e) => _buildVerticalCard(e, counts)).toList(),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateEventScreen())),
        backgroundColor: const Color(0xFFFF9900),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: const InputDecoration(
          icon: Icon(Icons.search, color: Colors.white54),
          hintText: 'Rechercher...',
          hintStyle: TextStyle(color: Colors.white30),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return IconButton(
      onPressed: () => setState(() => _sortMode = _sortMode == 'date' ? 'popular' : 'date'),
      icon: Icon(Icons.tune_rounded, color: _sortMode == 'popular' ? const Color(0xFFFF9900) : Colors.white54),
    );
  }

  Widget _buildPopularSection(List<Evenement> events, Map<String, int> counts) {
    return SizedBox(
      height: 260,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 15),
        itemBuilder: (context, index) => _buildPopularCard(events[index], counts),
      ),
    );
  }

  Widget _buildPopularCard(Evenement event, Map<String, int> counts) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailScreen(event: event))),
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              child: Image.network(
                event.imageUrl ?? '',
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: Colors.white10, child: const Icon(Icons.image, color: Colors.white24)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.titre, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Color(0xFFFF9900)),
                      const SizedBox(width: 4),
                      Expanded(child: Text(event.lieu, style: const TextStyle(color: Colors.white54, fontSize: 12), maxLines: 1)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('${counts[event.id] ?? 0} participants', style: const TextStyle(color: Color(0xFFFF9900), fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalCard(Evenement event, Map<String, int> counts) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailScreen(event: event))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                event.imageUrl ?? '',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: Colors.white10),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('dd MMM, yyyy').format(event.date), style: const TextStyle(color: Color(0xFFFF9900), fontSize: 11)),
                  const SizedBox(height: 4),
                  Text(event.titre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(event.lieu, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}