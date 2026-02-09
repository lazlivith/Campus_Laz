# 🔐 Règles Firebase Storage - Campus Life

## Configuration des règles

Allez dans **Firebase Console > Storage > Règles** et remplacez tout par ceci:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // ===== PHOTOS DE PROFIL =====
    match /profiles/{userId}/{allPaths=**} {
      // Chacun peut lire toutes les photos de profil
      allow read: if true;
      
      // Chacun ne peut modifier que ses propres photos
      allow write: if request.auth.uid == userId;
    }
    
    // ===== PHOTOS D'ÉVÉNEMENTS =====
    match /events/{eventId}/{allPaths=**} {
      // Tout le monde peut lire les photos d'événements
      allow read: if true;
      
      // Seuls les utilisateurs connectés peuvent uploader
      allow write: if request.auth.uid != null;
    }
    
    // ===== PAR DÉFAUT: REFUSER =====
    match /{allPaths=**} {
      allow read, write: if false;
    }
  }
}
```

**Cliquez sur "Publier" pour appliquer les règles.**

---

## ✅ Vérification

Après avoir appliqué les règles, testez:

1. **Photo de profil**:
   - Allez au profil
   - Cliquez sur la caméra
   - Sélectionnez une photo de votre galerie
   - Vérifiez que la vraie photo s'affiche (pas une URL fictive)

2. **Photo d'événement**:
   - Créez un nouvel événement
   - Sélectionnez une photo
   - Créez l'événement
   - Vérifiez que la photo s'affiche dans la liste

---

## 🐛 Si ça ne marche toujours pas

Vérifiez dans Firebase Console:

1. **Allez à Storage > Fichiers**
2. Cherchez les dossiers:
   - `profiles/` (pour les photos de profil)
   - `events/` (pour les photos d'événements)
3. Les fichiers devraient s'y trouver après upload

---

**Appliquez ces règles et testez!** 🚀
