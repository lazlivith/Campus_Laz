import 'package:cloud_firestore/cloud_firestore.dart';

// Chapitre 5.1 : Classes et Constructeurs
class Evenement {
  // Chapitre 2.1 : Immutabilité (final)
  // Une fois l'événement créé, ses données ne changent pas en mémoire.
  final String id;
  final String titre;
  final DateTime date;
  final String lieu;
  
  // Chapitre 6.1 : Null Safety (Nullable Type)
  // La description et l'image peuvent être absentes (null).
  final String? description;
  final String? imageUrl; // Nullable car une photo peut être absente
  final String? creatorId; // ID de l'utilisateur qui a créé l'événement

  // Chapitre 3.2.2 : Paramètres Nommés (Named Parameters)
  // Utilisation de 'required' pour les champs obligatoires.
  const Evenement({
    required this.id,
    required this.titre,
    required this.date,
    required this.lieu,
    this.description,
    this.imageUrl,
    this.creatorId,
  });

  // Chapitre 5.1 : Constructeur Factory
  // Indispensable pour convertir les Maps (JSON) venant du backend (Step 4).
  factory Evenement.fromJson(Map<String, dynamic> json, String id) {
    return Evenement(
      id: id,
      titre: json['titre'] as String,
      date: (json['date'] is Timestamp) 
          ? (json['date'] as Timestamp).toDate()
          : DateTime.parse(json['date'] as String),
      lieu: json['lieu'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?, // Récupération du champ photo
      creatorId: json['creatorId'] as String?,
    );
  }

  // Méthode pour convertir l'objet en Map pour l'envoyer à Firestore
  // L'ID n'est pas inclus car il est géré en tant qu'ID de document.
  Map<String, dynamic> toJson() {
    return {
      'titre': titre,
      'date': Timestamp.fromDate(date),
      'lieu': lieu,
      'description': description,
      'imageUrl': imageUrl,
      'creatorId': creatorId,
    };
  }
}