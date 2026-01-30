class Etudiant {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  
  // Chapitre 6.3 : Late Initialization (Exemple d'utilisation potentielle)
  // Ici on reste sur du final standard pour le modèle de données.
  
  const Etudiant({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });
}