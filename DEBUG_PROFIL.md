# 🔍 Guide de débogage - Profil introuvable

## 📝 Logs de débogage ajoutés

J'ai ajouté des logs détaillés dans `student_profile_screen.dart`. Quand vous exécutez l'app, vous verrez dans la console Flutter:

```
🔍 DEBUG - UID utilisateur: d8k2Hj9Ks2k...
✅ DEBUG - Données du profil: {nom: Dupont, prenom: Jean, email: test@ynov.com, ...}
```

Ou en cas d'erreur:

```
❌ DEBUG - Document n'existe pas pour UID: d8k2Hj9Ks2k...
```

---

## 🧪 Procédure de test complète

### Étape 1: Nettoyer et relancer
```bash
flutter clean
flutter pub get
flutter run
```

### Étape 2: Créer un nouvel utilisateur

1. **Ouvrez l'app**
2. **Cliquez sur "S'inscrire"**
3. **Remplissez tous les champs**:
   - Prénom: `Jean`
   - Nom: `Dupont`
   - Email: `jean.dupont@test.com`
   - Mot de passe: `Password123!`
   - Âge: `20`
   - Téléphone: `0612345678`
   - Ville: `Paris`
   - Pays: `France`

4. **Cliquez sur "Finaliser l'inscription"**

### Étape 3: Observer les logs

**Dans la console Flutter** (en bas de VS Code), vous verrez:

#### ✅ Si ça marche:
```
🔍 DEBUG - UID utilisateur: Jkd83Hsk9K2...
✅ DEBUG - Données du profil: {nom: Dupont, prenom: Jean, email: jean.dupont@test.com, ...}
```

#### ❌ Si le profil n'existe pas:
```
🔍 DEBUG - UID utilisateur: Jkd83Hsk9K2...
⚠️ DEBUG - Pas de données pour UID: Jkd83Hsk9K2...
❌ DEBUG - Document n'existe pas pour UID: Jkd83Hsk9K2...
```

---

## 🔍 Diagnostic selon les logs

### Cas 1: "Document n'existe pas"

**Cause possible**: L'inscription n'a pas sauvegardé les données

**Solutions**:
1. Vérifiez dans **Firebase Console > Firestore > Collection `users`**
2. Cherchez un document avec l'ID = l'UID de l'utilisateur
3. Si absent → **L'inscription n'enregistre pas les données**

**À vérifier**:
- ✅ L'enregistrement Auth a-t-il réussi? (Allez dans **Firebase Console > Authentication**)
- ✅ Y a-t-il une erreur Firestore? (Vérifiez les logs Flutter)
- ✅ Les règles Firestore permettent l'écriture? (Utilisez les règles du fichier `FIRESTORE_REGLES_SECURITE.md`)

### Cas 2: "Erreur Firestore"

**Affichage**: `Erreur: [permission-denied] Missing or insufficient permissions`

**Cause**: Les règles Firestore bloquent l'accès

**Solution**: Appliquez les règles du fichier `FIRESTORE_REGLES_SECURITE.md`

### Cas 3: Aucun log du tout

**Cause**: Le `FutureBuilder` ne s'exécute même pas

**Vérification**:
- ✅ Êtes-vous dans `HomeScreen` (onglet Profil)?
- ✅ L'utilisateur est-il connecté? (Vérifiez que vous avez fait "S'inscrire")
- ✅ Pas d'erreur à la compilation? (Vérifiez `flutter run`)

---

## 🛠️ Test manuel avec Firebase Console

### Créer un utilisateur de test

1. **Firebase Console > Authentication**
2. **Add User**
   - Email: `test@ynov.com`
   - Password: `Test123!`
3. **Copier l'UID** (ex: `Jkd83Hsk9K2...`)

### Créer manuellement le document dans Firestore

1. **Firebase Console > Firestore Database**
2. **Collection > `users` (créer si absente)**
3. **Document > Utiliser l'UID comme ID**
   
   ```
   Document ID: Jkd83Hsk9K2...
   
   Champs:
   - nom: "Dupont"
   - prenom: "Jean"
   - email: "test@ynov.com"
   - phone: "0612345678"
   - ville: "Paris"
   - pays: "France"
   - age: 20
   - createdAt: (timestamp actuel)
   ```

4. **Save**

### Tester dans l'app

1. Se connecter avec `test@ynov.com` / `Test123!`
2. Allez à l'onglet "Profil"
3. **Les données doivent s'afficher immédiatement**
4. **Vérifiez les logs**: `✅ DEBUG - Données du profil: ...`

---

## 📊 Points de vérification

| Point | Comment vérifier | Résultat attendu |
|-------|-----------------|------------------|
| **UID correspond** | Comparez UID dans logs vs Firebase Console > Authentication | `Jkd83Hsk9K2...` = `Jkd83Hsk9K2...` |
| **Document existe** | Firebase Console > Firestore > `users` collection | Document avec ID = UID |
| **Champs corrects** | Vérifiez les champs du document | `nom`, `prenom`, `email`, etc. |
| **Règles OK** | Vérifiez les règles Firestore | `allow read: if request.auth.uid == userId` |
| **Pas d'erreur** | Vérifiez console Flutter | Pas de message ❌ |

---

## 🚀 Étapes de résolution

### Si le document n'existe pas après inscription:

1. **Vérifiez l'enregistrement Auth**:
   ```
   Firebase Console > Authentication > Cherchez l'utilisateur
   ```

2. **Vérifiez les logs Firestore**:
   ```
   Firebase Console > Firestore > Logs
   Cherchez les erreurs d'écriture
   ```

3. **Vérifiez les règles Firestore**:
   ```
   Firebase Console > Firestore > Règles
   Vérifiez qu'on peut écrire dans users/{uid}
   ```

4. **Relancez l'inscription**:
   ```
   flutter run
   Se réinscrire
   Vérifier les logs
   ```

### Si le document existe mais ne s'affiche pas:

1. **Vérifiez les règles de lecture**:
   ```
   La règle doit permettre: allow read: if request.auth.uid == userId
   ```

2. **Vérifiez que vous êtes connecté**:
   ```
   print('Utilisateur connecté: ${user.uid}');
   ```

3. **Vérifiez l'UID exactement**:
   ```
   Comparez l'UID des logs avec l'ID du document dans Firestore
   ```

---

## ✅ Checklist finale

- [ ] Utilisateur créé dans Firebase Authentication?
- [ ] Document `users/{uid}` existe dans Firestore?
- [ ] Champs `nom`, `prenom`, `email` remplis?
- [ ] Règles Firestore appliquées?
- [ ] Pas d'erreur dans les logs Flutter?
- [ ] App relancée après les changements?
- [ ] Message ✅ DEBUG dans la console?

---

**Exécutez `flutter run` et partagez les logs de la console si ça ne marche pas!** 🔍
