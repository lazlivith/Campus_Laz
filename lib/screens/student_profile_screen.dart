import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campus_life/models/etudiant.dart';
import 'package:image_picker/image_picker.dart';
import 'package:campus_life/services/upload_service.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  bool _isUpdating = false;
  final UploadService _uploadService = UploadService();
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndUploadPhoto(String uid) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (image != null) {
      setState(() => _isUpdating = true);
      try {
        final bytes = await image.readAsBytes();
        String? imageUrl = await _uploadService.uploadImageBytes(bytes, filename: image.name);
        
        if (imageUrl != null) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .update({'photoUrl': imageUrl});

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("✅ Photo mise à jour !"), backgroundColor: Colors.green),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur: $e"), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(backgroundColor: Color(0xFF11111E), body: Center(child: Text("Non connecté", style: TextStyle(color: Colors.white))));

    return Scaffold(
      backgroundColor: const Color(0xFF11111E),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Profil Étudiant", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1E2C), Color(0xFF11111E)],
          ),
        ),
        child: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFFF9900)));
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("Profil introuvable", style: TextStyle(color: Colors.white)));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;
            final etudiant = Etudiant.fromJson(data, user.uid);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 120),
                  
                  // Section Header Profil (Image)
                  Center(
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFFF9900).withOpacity(0.5), width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.white10,
                            backgroundImage: etudiant.photoUrl != null ? NetworkImage(etudiant.photoUrl!) : null,
                            child: etudiant.photoUrl == null 
                                ? const Icon(Icons.person_rounded, size: 70, color: Colors.white24) 
                                : null,
                          ),
                        ),
                        GestureDetector(
                          onTap: _isUpdating ? null : () => _pickAndUploadPhoto(user.uid),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF9900),
                              shape: BoxShape.circle,
                            ),
                            child: _isUpdating
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  Text("${etudiant.prenom} ${etudiant.nom}", 
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const Text("Étudiant Ynov", style: TextStyle(color: Colors.white54, fontSize: 14)),
                  
                  const SizedBox(height: 40),

                  // Section Informations (Cards)
                  _buildProfileSection("Informations Personnelles", [
                    _buildInfoTile(Icons.alternate_email_rounded, "Email", etudiant.email),
                    _buildInfoTile(Icons.phone_android_rounded, "Téléphone", etudiant.phone ?? "Non renseigné"),
                    _buildInfoTile(Icons.cake_outlined, "Âge", "${etudiant.age} ans"),
                  ]),

                  const SizedBox(height: 20),

                  _buildProfileSection("Localisation", [
                    _buildInfoTile(Icons.location_city_rounded, "Ville", etudiant.ville ?? "Non renseigné"),
                    _buildInfoTile(Icons.public_rounded, "Pays", etudiant.pays ?? "Non renseigné"),
                  ]),

                  const SizedBox(height: 40),

                  // Bouton Déconnexion (Style Figma)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () => FirebaseAuth.instance.signOut(),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text("Se déconnecter", style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withOpacity(0.1),
                        foregroundColor: Colors.redAccent,
                        elevation: 0,
                        side: const BorderSide(color: Colors.redAccent, width: 0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Widget pour grouper les infos
  Widget _buildProfileSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(title, style: const TextStyle(color: Color(0xFFFF9900), fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  // Widget pour chaque ligne d'info
  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 20),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}