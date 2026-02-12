import 'dart:io';
import 'dart:typed_data';
import 'package:campus_life/models/evenement.dart';
import 'package:campus_life/services/notification_service.dart';
import 'package:campus_life/services/upload_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UploadService _uploadService = UploadService();

  // --- ÉVÉNEMENTS EN TEMPS RÉEL ---
  
  // Remplacement du Future par un Stream pour une mise à jour instantanée de l'UI
  Stream<List<Evenement>> getEvenementsStream() {
    return _db
        .collection('evenements')
        .orderBy('date', descending: false) // Du plus proche au plus lointain
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Evenement.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Ajouter un nouvel événement (avec gestion d'image via ImgBB)
  Future<void> addEvenement({
    required String titre,
    required DateTime date,
    required String lieu,
    String? description,
    String? imagePath,
    Uint8List? imageBytes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Non connecté');

    String? imageUrl;
    try {
      if (imageBytes != null) {
        imageUrl = await _uploadService.uploadImageBytes(imageBytes);
      } else if (imagePath != null) {
        // Upload via ImgBB
        imageUrl = await _uploadService.uploadImage(File(imagePath));
        if (imageUrl != null) {
          print('✅ Image uploadée: $imageUrl');
        } else {
          print('⚠️ Upload ImgBB échoué, création sans image');
        }
      }

      await _db.collection('evenements').add({
        'titre': titre,
        'date': Timestamp.fromDate(date),
        'lieu': lieu,
        'description': description,
        'imageUrl': imageUrl,
        'creatorId': user.uid,
      });
      
      // 📢 Créer une notification pour tous les utilisateurs
      await _createEventCreatedNotification(titre);
      
      print('✅ Événement créé avec succès');
    } catch (e) {
      print('❌ Erreur addEvenement: $e');
      rethrow;
    }
  }

  // Créer une notification "event_created" pour tous les utilisateurs
  Future<void> _createEventCreatedNotification(String eventTitle) async {
    try {
      // Récupérer tous les utilisateurs
      final usersSnapshot = await _db.collection('users').get();
      
      // Créer une notification pour chaque utilisateur
      for (var userDoc in usersSnapshot.docs) {
        final userId = userDoc.id;
        await _db.collection('notifications').add({
          'userId': userId,
          'title': '✨ Nouvel événement',
          'message': '$eventTitle a été créé',
          'type': 'event_created',
          'timestamp': FieldValue.serverTimestamp(),
          'read': false,
        });
      }
      print('✅ Notifications event_created créées');
    } catch (e) {
      print('⚠️ Erreur notification event_created: $e');
    }
  }

  // --- SYSTÈME D'INSCRIPTION ---

  Future<bool> sinscrire(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final existing = await _db
        .collection('inscription')
        .where('idEtudiant', isEqualTo: user.uid)
        .where('idEvenement', isEqualTo: eventId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      return false;
    }

    await _db.collection('inscription').add({
      'idEtudiant': user.uid,
      'idEvenement': eventId,
      'dateInscription': FieldValue.serverTimestamp(),
    });

    // 📢 Créer une notification d'inscription pour l'utilisateur
    await _createInscriptionNotification(eventId);
    return true;
  }

  Future<void> desinscrire(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final existing = await _db
        .collection('inscription')
        .where('idEtudiant', isEqualTo: user.uid)
        .where('idEvenement', isEqualTo: eventId)
        .get();

    for (final doc in existing.docs) {
      await _db.collection('inscription').doc(doc.id).delete();
    }
  }

  Stream<bool> isInscritStream(String eventId) {
    final user = _auth.currentUser;
    if (user == null) return Stream<bool>.value(false);

    return _db
        .collection('inscription')
        .where('idEtudiant', isEqualTo: user.uid)
        .where('idEvenement', isEqualTo: eventId)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  // Créer une notification pour l'inscription à un événement
  Future<void> _createInscriptionNotification(String eventId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Récupérer le titre de l'événement
      final eventDoc = await _db.collection('evenements').doc(eventId).get();
      final eventTitle = eventDoc.data()?['titre'] ?? 'Événement';

      await _db.collection('notifications').add({
        'userId': user.uid,
        'title': '✓ Inscription confirmée',
        'message': 'Vous êtes inscrit à $eventTitle',
        'type': 'inscription',
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });
      print('✅ Notification inscription créée');
    } catch (e) {
      print('⚠️ Erreur notification inscription: $e');
    }
  }

  // Récupérer les événements auxquels l'utilisateur est inscrit
  Future<List<Evenement>> getMesInscriptions() async {
    final user = _auth.currentUser;
    if (user == null) return []; // Retourne une liste vide si non connecté

    final inscriptions = await _db
        .collection('inscription')
        .where('idEtudiant', isEqualTo: user.uid)
        .get();

    if (inscriptions.docs.isEmpty) return [];

    final eventIds = inscriptions.docs.map((doc) => doc.data()['idEvenement'] as String).toList();

    final eventsSnapshot = await _db
        .collection('evenements')
        .where(FieldPath.documentId, whereIn: eventIds)
        .get();

    return eventsSnapshot.docs.map((doc) => Evenement.fromJson(doc.data(), doc.id)).toList();
  }

  Stream<List<Evenement>> getMesInscriptionsStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream<List<Evenement>>.value([]);

    return _db
        .collection('inscription')
        .where('idEtudiant', isEqualTo: user.uid)
        .snapshots()
        .asyncMap((inscriptions) async {
      if (inscriptions.docs.isEmpty) return <Evenement>[];

      final eventIds = inscriptions.docs
          .map((doc) => doc.data()['idEvenement'] as String)
          .toList();

      final eventsSnapshot = await _db
          .collection('evenements')
          .where(FieldPath.documentId, whereIn: eventIds)
          .get();

      return eventsSnapshot.docs
          .map((doc) => Evenement.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  // Mettre à jour un événement et notifier les inscrits
  Future<void> updateEvenement(
    String eventId, {
    required String titre,
    required DateTime date,
    required String lieu,
    String? description,
    String? imagePath,
    Uint8List? imageBytes,
  }) async {
    try {
      String? imageUrl;
      if (imageBytes != null) {
        imageUrl = await _uploadService.uploadImageBytes(imageBytes);
      } else if (imagePath != null) {
        imageUrl = await _uploadService.uploadImage(File(imagePath));
      }

      await _db.collection('evenements').doc(eventId).update({
        'titre': titre,
        'date': Timestamp.fromDate(date),
        'lieu': lieu,
        'description': description,
        if (imageUrl != null) 'imageUrl': imageUrl,
      });

      // 📢 Notifier tous les utilisateurs inscrits à cet événement
      await _notifyEventUpdate(eventId, titre);
      
      print('✅ Événement mis à jour avec succès');
    } catch (e) {
      print('❌ Erreur updateEvenement: $e');
      rethrow;
    }
  }


  // Notifier les utilisateurs inscrits d'une mise à jour d'événement
  Future<void> _notifyEventUpdate(String eventId, String eventTitle) async {
    try {
      // Récupérer tous les utilisateurs inscrits à cet événement
      final inscriptions = await _db
          .collection('inscription')
          .where('idEvenement', isEqualTo: eventId)
          .get();

      // Créer une notification pour chaque inscrit
      for (var inscriptionDoc in inscriptions.docs) {
        final userId = inscriptionDoc.data()['idEtudiant'];
        await _db.collection('notifications').add({
          'userId': userId,
          'title': '📝 Événement mis à jour',
          'message': '$eventTitle a été modifié',
          'type': 'event_updated',
          'timestamp': FieldValue.serverTimestamp(),
          'read': false,
        });
      }
      print('✅ Notifications event_updated créées');
    } catch (e) {
      print('⚠️ Erreur notification event_updated: $e');
    }
  }
}