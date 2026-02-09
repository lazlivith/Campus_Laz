import 'package:flutter/material.dart';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/data_service.dart';
import 'package:campus_life/screens/event_detail_screen.dart';
import 'package:campus_life/screens/create_event_screen.dart';
import 'package:intl/intl.dart'; // Pour un formatage de date propre (Chapitre 4)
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
  String _sortMode = 'date'; // date | popular

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Gris très clair style Figma
      body: StreamBuilder<List<Evenement>>(
        stream: _dataService.getEvenementsStream(), // On écoute le flux réel
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun événement pour le moment 🎓"));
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
                if (q.isEmpty) return true;
                return event.titre.toLowerCase().contains(q) ||
                    event.lieu.toLowerCase().contains(q);
              }).toList();

              if (_sortMode == 'popular') {
                filtered.sort((a, b) =>
                    (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0));
              } else {
                filtered.sort((a, b) => a.date.compareTo(b.date));
              }

              final popular = [...filtered]
                ..sort((a, b) =>
                    (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0));
              final popularEvents = popular.take(2).toList();
              final newEvents = filtered;

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildSearchBar(),
                  const SizedBox(height: 16),
                  _buildFilterRow(),
                  const SizedBox(height: 12),
                  const Text('🔥 Popular Event',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: popularEvents.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        return _buildPopularCard(popularEvents[index], counts);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('New Event',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () {},
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...newEvents.map((e) => _buildListTile(e, counts)).toList(),
                ],
              );
            },
          );
        },
      ),
      
      // Floating Action Button modernisé
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateEventScreen()),
          );
        },
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Créer", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Image.asset(
        'assets/ynovlogo2.png',
        height: 40,
        fit: BoxFit.contain,
        cacheHeight: 80,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Rechercher un événement',
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/ynovlogo2.png',
            height: 22,
            fit: BoxFit.contain,
            cacheHeight: 44,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Row(
      children: [
        ChoiceChip(
          label: const Text('Date'),
          selected: _sortMode == 'date',
          onSelected: (_) => setState(() => _sortMode = 'date'),
        ),
        const SizedBox(width: 10),
        ChoiceChip(
          label: const Text('Popularité'),
          selected: _sortMode == 'popular',
          onSelected: (_) => setState(() => _sortMode = 'popular'),
        ),
      ],
    );
  }

  Widget _buildPopularCard(Evenement event, Map<String, int> counts) {
    final String formattedDate = DateFormat('dd MMM').format(event.date);
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final canEdit = userId != null && event.creatorId == userId;
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final cacheW = (160 * dpr).round();
    final cacheH = (110 * dpr).round();

    return SizedBox(
      width: 160,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => EventDetailScreen(event: event)),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    child: (event.imageUrl != null && event.imageUrl!.isNotEmpty)
                        ? Image.network(
                            event.imageUrl!,
                            height: 110,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            cacheWidth: cacheW,
                            cacheHeight: cacheH,
                            errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                          )
                        : _buildPlaceholder(),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        formattedDate,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  if (canEdit)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateEventScreen(eventToEdit: event),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.edit, size: 14, color: Colors.blueAccent),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.titre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.lieu,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey[600], fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${counts[event.id] ?? 0} inscrits',
                        style: const TextStyle(fontSize: 11, color: Colors.blueAccent)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(Evenement event, Map<String, int> counts) {
    final String formattedDate = DateFormat('dd MMM yyyy').format(event.date);
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final canEdit = userId != null && event.creatorId == userId;
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final cacheW = (54 * dpr).round();
    final cacheH = (54 * dpr).round();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: (event.imageUrl != null && event.imageUrl!.isNotEmpty)
                ? Image.network(
                    event.imageUrl!,
                    height: 54,
                    width: 54,
                    fit: BoxFit.cover,
                    cacheWidth: cacheW,
                    cacheHeight: cacheH,
                    errorBuilder: (context, error, stackTrace) => _buildPlaceholderSmall(),
                  )
                : _buildPlaceholderSmall(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.blueAccent)),
                const SizedBox(height: 4),
                Text(event.titre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(event.lieu,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text('${counts[event.id] ?? 0}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Text('inscrits', style: TextStyle(fontSize: 10, color: Colors.grey)),
              if (canEdit)
                IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.blueAccent),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateEventScreen(eventToEdit: event),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.blue[50],
      child: Icon(Icons.image_outlined, size: 50, color: Colors.blue[200]),
    );
  }

  Widget _buildPlaceholderSmall() {
    return Container(
      height: 54,
      width: 54,
      color: Colors.blue[50],
      child: Icon(Icons.image_outlined, size: 18, color: Colors.blue[200]),
    );
  }
}
