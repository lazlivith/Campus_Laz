import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campus_life/screens/event_list_screen.dart';
import 'package:campus_life/screens/student_profile_screen.dart';
import 'package:campus_life/screens/my_inscriptions_screen.dart';
import 'package:campus_life/screens/NotificationsScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const EventListScreen(),
    const MyInscriptionsScreen(),
    const StudentProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  // Drawer aux couleurs Figma (Dark & Orange)
  Widget _buildDrawer(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    return Drawer(
      backgroundColor: const Color(0xFF11111E),
      child: Column(
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
            builder: (context, snapshot) {
              final userData = snapshot.data?.data() as Map<String, dynamic>?;
              final nom = userData?['nom'] ?? 'Utilisateur';
              final prenom = userData?['prenom'] ?? '';
              final photoUrl = userData?['photoUrl'];

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9900).withOpacity(0.1),
                  border: const Border(bottom: BorderSide(color: Colors.white10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white10,
                      backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                      child: photoUrl == null ? const Icon(Icons.person, size: 40, color: Color(0xFFFF9900)) : null,
                    ),
                    const SizedBox(height: 15),
                    Text('$prenom $nom', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(user?.email ?? '', style: const TextStyle(fontSize: 13, color: Colors.white54)),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildDrawerItem(context, Icons.explore_rounded, 'Découvrir', 0),
                _buildDrawerItem(context, Icons.confirmation_number_rounded, 'Mes Inscriptions', 1),
                _buildDrawerItem(context, Icons.person_rounded, 'Mon Profil', 2),
                _buildDrawerItem(context, Icons.notifications_rounded, 'Notifications', -1, isNav: false),
              ],
            ),
          ),
          const Divider(color: Colors.white10),
          _buildDrawerItem(context, Icons.logout_rounded, 'Déconnexion', -1, isDestructive: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, int index, {bool isDestructive = false, bool isNav = true}) {
    bool isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : (isSelected ? const Color(0xFFFF9900) : Colors.white54)),
      title: Text(title, style: TextStyle(color: isDestructive ? Colors.redAccent : (isSelected ? Colors.white : Colors.white70), fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      onTap: () {
        Navigator.pop(context);
        if (isNav && index != -1) {
          setState(() => _selectedIndex = index);
        } else if (title == 'Notifications') {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
        } else if (isDestructive) {
          FirebaseAuth.instance.signOut();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111E), // Fond sombre Ynov Figma
      drawer: _buildDrawer(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'CAMPUS LIFE',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 20, color: Colors.white),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20, top: 10),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BottomNavigationBar(
            elevation: 0,
            backgroundColor: const Color(0xFF1E1E2C), // Gris foncé figma
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            selectedItemColor: const Color(0xFFFF9900), // Orange Figma
            unselectedItemColor: Colors.white24,
            showSelectedLabels: true,
            showUnselectedLabels: false,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Découvrir'),
              BottomNavigationBarItem(icon: Icon(Icons.confirmation_number_rounded), label: 'Mes Inscriptions'),
              BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}