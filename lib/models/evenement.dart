// Chapitre 5.1 : Classes et Constructeurs
class Evenement {
  // Chapitre 2.1 : Immutabilité (final)
  // Une fois l'événement créé, ses données ne changent pas en mémoire.
  final String id;
  final String titre;
  final DateTime date;
  final String lieu;
  
  // Chapitre 6.1 : Null Safety (Nullable Type)
  // La description peut être absente (null).
  final String? description;
  final double prix;

  // Chapitre 3.2.2 : Paramètres Nommés (Named Parameters)
  // Utilisation de 'required' pour les champs obligatoires.
  const Evenement({
    required this.id,
    required this.titre,
    required this.date,
    required this.lieu,
    this.description,
    this.prix = 0.0, // Valeur par défaut
  });

  // Chapitre 5.1 : Constructeur Factory
  // Indispensable pour convertir les Maps (JSON) venant du backend (Step 4).
  factory Evenement.fromJson(Map<String, dynamic> json) {
    return Evenement(
      id: json['id'] as String,
      titre: json['titre'] as String,
      date: DateTime.parse(json['date'] as String),
      lieu: json['lieu'] as String,
      description: json['description'] as String?,
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0, // Chapitre 6.2 : Coalescence (??)
    );
  }
}