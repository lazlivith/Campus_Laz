class Etudiant {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String? phone;
  final String? ville;
  final String? pays;
  final int? age;
  // Chapitre 6.1 : Null Safety
  // L'URL peut être nulle si l'étudiant n'a pas encore de photo
  final String? photoUrl;
  
  const Etudiant({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.phone,
    this.ville,
    this.pays,
    this.age,
    this.photoUrl,
  });

  // Chapitre 5.1 : Constructeur Factory pour le mapping JSON (Firestore)
  factory Etudiant.fromJson(Map<String, dynamic> json, String id) {
    return Etudiant(
      id: id,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      ville: json['ville'],
      pays: json['pays'],
      age: json['age'],
      // Chapitre 7.2 : Extraction sécurisée de la Map
      photoUrl: json['photoUrl'],
    );
  }
}