# 🧪 Guide de test complet - Campus Life

## ✅ Checklist de vérification

### 1. Structure Firestore attendue

Après l'inscription d'un utilisateur, vérifiez cette structure:

```
Firestore Database
├── users/
│   └── {userId}/
│       ├── age: 0
│       ├── createdAt: Timestamp
│       ├── email: "user@ynov.com"
│       ├── nom: "Dupont"
│       ├── phone: "0612345678"
│       ├── pays: "France"
│       ├── photoUrl: null
│       ├── prenom: "Jean"
│       └── ville: "Paris"
│
├── evenements/
│   └── {eventId}/
│       ├── titre: "Concert Campus"
│       ├── date: Timestamp
│       ├── lieu: "Auditorium"
│       ├── description: "..."
│       ├── imageUrl: "https://..."
│       └── creatorId: "{userId}"
│
└── inscription/
    └── {docId}/
        ├── idEtudiant: "{userId}"
        ├── idEvenement: "{eventId}"
        └── dateInscription: Timestamp
```

---

## 🧪 Tests d'inscription

### Test 1: Inscription réussie
1. Ouvrez l'app
2. Cliquez sur "S'inscrire"
3. Remplissez tous les champs:
   - Prénom: "Jean"
   - Nom: "Dupont"
   - Email: "jean.dupont@ynov.com"
   - Mot de passe: "Password123!"
   - Âge: "20"
   - Téléphone: "0612345678"
   - Ville: "Paris"
   - Pays: "France"
4. Cliquez sur "Finaliser l'inscription"

**Résultats attendus**:
- ✅ Message vert: "✓ Inscription réussie ! Bienvenue sur Campus Life"
- ✅ Redirection vers la home page après 2 secondes
- ✅ Données visibles dans Firestore sous `users/{uid}`

### Test 2: Email déjà utilisé
1. Essayez de créer un compte avec un email existant
2. **Attendu**: Message d'erreur rouge

### Test 3: Mot de passe faible
1. Essayez avec un mot de passe court (< 6 caractères)
2. **Attendu**: Message d'erreur "Le mot de passe est trop faible"

---

## 🎉 Tests d'événements

### Test 1: Créer un événement
1. Allez à l'onglet "Découvrir" (accueil)
2. Cliquez sur le bouton bleu "Créer" en bas à droite
3. Remplissez:
   - Titre: "Concert Campus"
   - Lieu: "Auditorium Principal"
   - Description: "Concert classique gratuit"
   - Cliquez pour ajouter une photo
4. Sélectionnez une date (par ex: 10 février 2026)
5. Cliquez sur "Créer l'événement"

**Résultats attendus**:
- ✅ Message vert: "✓ Événement créé avec succès !"
- ✅ Retour à la liste des événements
- ✅ Nouvel événement visible dans la liste
- ✅ Données dans Firestore:
  - `titre`: "Concert Campus"
  - `lieu`: "Auditorium Principal"
  - `date`: Timestamp correct

### Test 2: Voir les détails d'un événement
1. Cliquez sur un événement de la liste
2. Vérifiez que tous les champs s'affichent correctement:
   - Titre
   - Date formatée
   - Lieu
   - Description
   - Image

### Test 3: S'inscrire à un événement
1. Depuis les détails d'un événement
2. Cliquez sur "S'inscrire"
3. **Attendu**: Ajout de l'inscription dans Firestore:
   - Collection: `inscription`
   - Champs: `idEtudiant`, `idEvenement`, `dateInscription`

---

## 👤 Tests du profil

### Test 1: Affichage du profil
1. Allez à l'onglet "Profil" (en bas à droite)
2. Vérifiez que s'affichent:
   - Nom et prénom
   - Email
   - Photo (ou icône par défaut)

**Résultats attendus**:
- ✅ Données chargées depuis Firestore
- ✅ Format: "Jean Dupont"
- ✅ Email: "jean.dupont@ynov.com"

### Test 2: Modifier la photo
1. Cliquez sur l'icône caméra (sur l'avatar)
2. Sélectionnez une image de la galerie
3. **Attendu**:
   - Message vert: "Profil mis à jour !"
   - Photo mise à jour dans Firestore

### Test 3: Mes inscriptions
1. Cliquez sur "Mes Inscriptions" dans le profil
2. Vérifiez que s'affichent les événements auxquels vous êtes inscrit

---

## 🔐 Sécurité Firestore (Important!)

### Règles recommandées

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Les utilisateurs ne peuvent lire/modifier que leur profil
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Tout le monde peut lire les événements
    match /evenements/{eventId} {
      allow read: if true;
      // Seul l'auteur peut modifier/supprimer
      allow write: if request.auth.uid == resource.data.creatorId;
      // Les utilisateurs authentifiés peuvent créer
      allow create: if request.auth.uid != null;
    }
    
    // Inscriptions: chacun gère ses propres inscriptions
    match /inscription/{docId} {
      allow read: if request.auth.uid == resource.data.idEtudiant;
      allow create: if request.auth.uid == request.resource.data.idEtudiant;
      allow delete: if request.auth.uid == resource.data.idEtudiant;
    }
  }
}
```

---

## 🐛 Débogage en cas de problème

### Le profil ne s'affiche pas
```
Vérification:
1. Utilisateur authentifié? (devrait être dans HomeScreen)
2. Données dans Firestore? (collection users/{uid})
3. Les champs correspondent? (nom, prenom, email, etc)
4. Logs de l'app? (vérifier les erreurs)
```

### Les événements ne s'affichent pas
```
Vérification:
1. Collection evenements existe? (Firestore)
2. Les documents ont tous les champs? (titre, date, lieu, etc)
3. DataService.getEvenementsStream() fonctionne?
4. Firestore rules permettent de lire?
```

### Inscription ne sauvegarde pas
```
Vérification:
1. Firebase Auth crée l'utilisateur? (Authentication tab)
2. Firestore recoit les données? (users collection)
3. Erreurs réseau/permissions?
4. Champs manquants ou mal nommés?
```

---

## 📸 Structure de fichier plist

Vérifiez que `ios/Runner/GoogleService-Info.plist` contient:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CLIENT_ID</key>
	<string>259093705664-v142rat9phovu7vpe9g3i3la9o865o9s.apps.googleusercontent.com</string>
	<key>REVERSED_CLIENT_ID</key>
	<string>com.googleusercontent.apps.259093705664-v142rat9phovu7vpe9g3i3la9o865o9s</string>
	<key>API_KEY</key>
	<string>AIzaSyBMOfgTapMwmY1rzNPovIBmSA22gWtFixw</string>
	<key>GCM_SENDER_ID</key>
	<string>259093705664</string>
	<key>PLIST_VERSION</key>
	<string>1</string>
	<key>BUNDLE_ID</key>
	<string>com.example.campus_life</string>
	<key>PROJECT_ID</key>
	<string>campusdata-190e9</string>
	<key>STORAGE_BUCKET</key>
	<string>campusdata-190e9.firebasestorage.app</string>
	<!-- ... autres clés ... -->
</dict>
</plist>
```

---

## 🚀 Commandes utiles

```bash
# Nettoyer et reconstruire
flutter clean
flutter pub get
flutter run

# Voir les logs
flutter logs

# Hot reload (pendant l'exécution)
r

# Hot restart (pendant l'exécution)
R

# Quitter
q
```

---

**Bonne chance avec les tests!** 🎉
