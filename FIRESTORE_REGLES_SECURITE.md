# 🔒 Règles de sécurité Firestore - Campus Life

## Configuration complète

Allez dans **Firebase Console > Firestore > Règles** et collez ceci:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // ===== UTILISATEURS =====
    // Les utilisateurs peuvent lire et modifier UNIQUEMENT leur propre profil
    match /users/{userId} {
      // Lecture: Chacun peut lire son propre profil
      allow read: if request.auth.uid == userId;
      
      // Écriture: Chacun peut modifier son propre profil
      allow write: if request.auth.uid == userId;
    }
    
    // ===== ÉVÉNEMENTS =====
    match /evenements/{eventId} {
      // Lecture: Tout le monde peut voir les événements (pas besoin d'être connecté)
      allow read: if true;
      
      // Création: Seuls les utilisateurs connectés peuvent créer un événement
      allow create: if request.auth.uid != null;
      
      // Modification/Suppression: Seul le créateur peut modifier ou supprimer
      allow update, delete: if request.auth.uid == resource.data.creatorId;
    }
    
    // ===== INSCRIPTIONS =====
    match /inscription/{docId} {
      // Lecture: On peut lire ses propres inscriptions
      allow read: if request.auth.uid == resource.data.idEtudiant;
      
      // Création: On crée une inscription pour soi-même
      allow create: if request.auth.uid == request.resource.data.idEtudiant;
      
      // Suppression: On supprime ses propres inscriptions
      allow delete: if request.auth.uid == resource.data.idEtudiant;
    }
    
    // ===== CATCH-ALL (Refuser par défaut) =====
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

**Collez cette configuration et cliquez sur "Publier".**

---

## ⚠️ Problèmes courants et solutions

### 1. "Profil introuvable" en premier accès
**Cause**: Les données ne se chargent que lors de l'inscription
**Solution**: C'est NORMAL. Après l'inscription et la redirection:
1. ✅ Allez à l'onglet "Profil"
2. ✅ Les données doivent s'afficher
3. ✅ Si ça ne marche toujours pas → voir ci-dessous

### 2. Document n'existe pas dans Firestore
**Comment vérifier**:
1. Allez dans Firebase Console
2. Firestore Database > Collection `users`
3. Cherchez un document avec l'ID de votre utilisateur
4. Vérifiez qu'il a les champs: `nom`, `prenom`, `email`, etc.

**Si le document n'existe pas**:
- Créer un utilisateur de test manuellement dans Firebase Console
- Ou vérifier que l'inscription ne fait pas d'erreur

### 3. Les règles Firestore bloquent l'accès
**Symptôme**: Erreur "Missing or insufficient permissions"
**Solution**: Utilisez les règles ci-dessus qui permettent l'accès

### 4. L'utilisateur n'est pas connecté
**Vérification dans le code**:
```dart
final user = FirebaseAuth.instance.currentUser;
if (user == null) {
  // L'utilisateur n'est pas connecté
  // Vous devriez être sur LoginScreen, pas HomeScreen
}
```

---

## ✅ Checklist de diagnostic

- [ ] L'utilisateur est bien enregistré dans Firebase Authentication?
- [ ] Un document `users/{uid}` existe dans Firestore?
- [ ] Le document a les champs `nom`, `prenom`, `email`?
- [ ] L'UID du document = UID de l'utilisateur authentifié?
- [ ] Les règles Firestore permettent la lecture?
- [ ] Pas d'erreur réseau ou de permission?

---

## 🧪 Test manuel

### Créer un utilisateur de test (si besoin)
1. Firebase Console > Authentication > Add User
2. Email: `test@ynov.com`
3. Password: `Test123!`
4. Puis créer manuellement un document dans Firestore:
   - Collection: `users`
   - Document ID: Copiez l'UID de l'utilisateur
   - Champs:
     ```
     nom: "Dupont"
     prenom: "Jean"
     email: "test@ynov.com"
     phone: "0612345678"
     ville: "Paris"
     pays: "France"
     createdAt: (current timestamp)
     ```

### Tester le profil
1. Se connecter avec `test@ynov.com` / `Test123!`
2. Aller à l'onglet "Profil"
3. Les données doivent s'afficher immédiatement

---

## 🔧 Logs pour déboguer

Ajoutez ces logs dans `student_profile_screen.dart` pour déboguer:

```dart
body: FutureBuilder<DocumentSnapshot>(
  future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
  builder: (context, snapshot) {
    // DEBUG: Afficher l'UID
    print('UID de l\'utilisateur: ${user.uid}');
    
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      // DEBUG: Afficher l'erreur
      print('Erreur Firestore: ${snapshot.error}');
      return Center(child: Text("Erreur: ${snapshot.error}"));
    }

    if (!snapshot.hasData) {
      print('Pas de données pour l\'UID: ${user.uid}');
      return const Center(child: Text("Aucune donnée"));
    }

    if (!snapshot.data!.exists) {
      // DEBUG: Le document n'existe pas
      print('Document n\'existe pas pour l\'UID: ${user.uid}');
      return const Center(child: Text("Profil introuvable."));
    }

    print('Données du profil: ${snapshot.data!.data()}');
    
    // ... reste du code
  },
),
```

**Vérifiez la console Flutter pour les messages DEBUG.**

---

## 📱 Points à vérifier

| Point | Vérification | Status |
|-------|-------------|--------|
| UID inscription = UID profil | Utilise `doc(userCredential.user!.uid)` | ✅ |
| Règles Firestore | Permet la lecture si `auth.uid == userId` | 🔄 |
| Document existe | Vérifier dans Firebase Console | 🔄 |
| Champs corrects | `nom`, `prenom`, `email`, etc. | 🔄 |
| Pas d'erreur réseau | Vérifier la console | 🔄 |

---

**Une fois ces règles appliquées, le profil devrait s'afficher!** 🎉
