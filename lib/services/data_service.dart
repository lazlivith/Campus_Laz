import 'package:campus_life/models/evenement.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DataService {
  // Module 2 : Lecture (Read) depuis Firebase Firestore
  Future<List<Evenement>> getEvenements() async {
    try {
      // Récupération de la collection 'evenements'
      final snapshot = await FirebaseFirestore.instance.collection('evenements').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Injection de l'ID du document Firestore dans les données
        data['id'] = doc.id;
        
        // Gestion des dates : Firestore renvoie un Timestamp, notre modèle attend une String ISO
        if (data['date'] is Timestamp) {
          data['date'] = (data['date'] as Timestamp).toDate().toIso8601String();
        }
        
        return Evenement.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception("Erreur lors de la récupération des événements: $e");
    }
  }
}