# Campus Life

Une application Flutter pour la gestion des événements sur le campus.

## À propos du projet

Ce projet est une application pratique développée dans le cadre du cours "Fltter". Il sert de démonstration des concepts fondamentaux du langage Dart appliqués au sein d'une application Flutter complète.

L'application permet aux étudiants de consulter, créer et s'inscrire à des événements du campus. Elle intègre des fonctionnalités telles que l'authentification des utilisateurs, les mises à jour des données en temps réel et les notifications.

## Fonctionnalités

*   **Authentification utilisateur** (Email/Mot de passe & Google Sign-In)
*   Consultation de la liste des événements à venir
*   Affichage des détails d'un événement
*   Création, mise à jour et gestion de ses propres événements
*   Inscription et désinscription aux événements
*   Mises à jour en temps réel pour la liste des événements et le statut d'inscription
*   Notifications pour les nouveaux événements, les mises à jour et les confirmations d'inscription

## Implémentation Technique & Concepts Dart Appliqués

Ce projet a été développé en suivant la "Documentation Technique Officielle" de Dart. Ci-dessous se trouve une correspondance entre les concepts clés du cours et leur mise en œuvre dans ce projet, comme en témoignent les commentaires dans le code.

### 1. Structure d'un programme (Chapitre 1.2)
*   Le point d'entrée de l'application est la fonction `main()` dans `lib/main.dart`, qui initialise Firebase et exécute le widget racine `CampusApp` à l'aide de `runApp()`.

### 2. Variables et Immutabilité (Chapitre 2.1)
*   **`final`**: Les classes de modèle comme `Evenement` (`lib/models/evenement.dart`) déclarent leurs propriétés comme `final` pour garantir qu'une fois un objet créé, son état ne peut pas être modifié. Cela favorise un flux d'état prévisible.
*   **`const`**: Utilisé abondamment pour les constructeurs de widgets (ex: `const HomeScreen()`) afin d'éviter les reconstructions inutiles, une optimisation de performance clé dans Flutter.

### 3. Fonctions et Paramètres (Chapitre 3.2)
*   **Paramètres Nommés (`required`)**: Tous les constructeurs de modèles et de widgets utilisent des paramètres nommés (ex: `Evenement({required this.titre, ...})`) pour la clarté et pour éviter les erreurs dans l'ordre des paramètres, ce qui est crucial pour les interfaces utilisateur complexes.

### 4. Programmation Orientée Objet (Chapitre 5)
*   **Classes et Constructeurs**: Le projet est structuré autour de classes comme `Evenement`, `Etudiant`, et diverses classes de service (`DataService`, `UploadService`).
*   **Constructeur `factory`**: Le constructeur `Evenement.fromJson()` est une `factory` qui démontre comment créer une instance d'objet à partir d'une `Map` (généralement à partir d'une réponse JSON de Firestore).

### 5. Null Safety (Chapitre 6)
*   **Types Nullables (`?`)**: Les champs optionnels dans les modèles, tels que `description` ou `imageUrl` dans la classe `Evenement`, sont déclarés comme nullables (`String?`) pour gérer explicitement les cas où les données pourraient être absentes.
*   **Opérateurs de Null Safety (`??`)**: Utilisé pour fournir des valeurs par défaut. Par exemple, dans `event_detail_screen.dart`, `event.description ?? "Aucune description fournie."` garantit que l'interface utilisateur affiche toujours une chaîne de caractères valide.

### 6. Collections et Manipulation (Chapitre 7)
*   **`List` et `Map`**: `List<Evenement>` est la structure de données principale pour afficher les événements. `Map<String, dynamic>` est fondamental pour interagir avec Firestore, à la fois pour envoyer des données (`toJson`) et les recevoir (`fromJson`).
*   **Méthodes de transformation (`.map`)**: La méthode `.map()` est utilisée dans `DataService` pour transformer une liste de documents Firestore (`snapshot.docs`) en une `List<Evenement>`.

### 7. Asynchronisme (Chapitre 8)
*   **`Future`, `async`, `await`**: La programmation asynchrone est au cœur de l'application. Toutes les interactions avec Firebase (authentification, lectures/écritures de base de données) et les requêtes réseau (téléchargements d'images) sont gérées à l'aide de `async/await` pour éviter de bloquer le thread de l'interface utilisateur. Voir `DataService` et `LoginScreen` pour des exemples.
*   **`Stream`**: Pour une expérience utilisateur réactive et en temps réel, l'application utilise les `Stream`s de Firestore. `DataService.getEvenementsStream()` fournit un flux d'événements que l'interface utilisateur (`HomeScreen`) écoute avec un `StreamBuilder`, reconstruisant automatiquement la liste lorsque les données changent dans la base de données.
