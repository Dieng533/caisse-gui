# 🚀 Guide Déploiement Vercel - GO'UP Tontine

## 📋 Prérequis

- Compte GitHub
- Compte Vercel
- Compte Supabase (ou Neon.tech)

## 🎯 Objectif

Déployer:
- ✅ Frontend Flutter Web sur Vercel
- ✅ Backend Node.js API sur Vercel
- ✅ Base de données PostgreSQL sur Supabase

---

## 📱 ÉTAPE 1: Déployer le Frontend Flutter

### 1.1 Créer le repository GitHub
```bash
cd goup_app
git init
git add .
git commit -m "Initial commit - Flutter Web Ready"
git branch -M main
git remote add origin https://github.com/votre-username/goup-app-web.git
git push -u origin main
```

### 1.2 Déployer sur Vercel
1. Aller sur [vercel.com](https://vercel.com)
2. Signer avec GitHub
3. Cliquer "Add New Project"
4. Sélectionner `goup-app-web`
5. Configuration:
   - **Framework Preset**: Flutter
   - **Build Command**: `flutter build web --release --base-href "/"`
   - **Output Directory**: `build/web`
   - **Install Command**: `flutter pub get`
6. Cliquer "Deploy"

### 1.3 Résultat
🎉 Votre frontend sera disponible: `https://goup-app-web.vercel.app`

---

## 🔧 ÉTAPE 2: Configurer la Base de Données

### 2.1 Créer compte Supabase
1. Aller sur [supabase.com](https://supabase.com)
2. Signer avec GitHub
3. Cliquer "New Project"
4. Nommer: `goup-database`
5. Mot de passe: Générer un mot de passe sécurisé
6. Région: Choisir la plus proche

### 2.2 Obtenir les informations de connexion
Dans le dashboard Supabase → Settings → Database:
```
Host: db.votre-projet.supabase.co
Port: 5432
Database: postgres
User: postgres
Password: [votre_mot_de_passe]
```

### 2.3 Créer les tables
Aller dans Supabase → SQL Editor et exécuter:

```sql
-- Table Users
CREATE TABLE Users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255) NOT NULL,
    telephone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255),
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'user',
    photo VARCHAR(255),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table Groupes
CREATE TABLE Groupes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom VARCHAR(255) NOT NULL,
    montantCotisation INTEGER NOT NULL,
    nombreMembres INTEGER NOT NULL,
    frequence VARCHAR(50) NOT NULL,
    inviteCode VARCHAR(10) UNIQUE NOT NULL,
    UserId UUID REFERENCES Users(id),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table Membres
CREATE TABLE Membres (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom VARCHAR(255) NOT NULL,
    telephone VARCHAR(20) NOT NULL,
    UserId UUID REFERENCES Users(id),
    GroupeId UUID REFERENCES Groupes(id),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## 🚀 ÉTAPE 3: Déployer le Backend

### 3.1 Préparer le repository
```bash
cd goup-backend
git init
git add .
git commit -m "Initial commit - Backend API Ready"
git branch -M main
git remote add origin https://github.com/votre-username/goup-backend-api.git
git push -u origin main
```

### 3.2 Déployer sur Vercel
1. Dans Vercel, cliquer "Add New Project"
2. Sélectionner `goup-backend-api`
3. Configuration:
   - **Framework Preset**: Node.js
   - **Build Command**: `npm install`
   - **Output Directory**: `.`
   - **Install Command**: `npm install`

### 3.3 Configurer les variables d'environnement
Dans Vercel → Project Settings → Environment Variables:

```env
DB_HOST=db.votre-projet.supabase.co
DB_PORT=5432
DB_NAME=postgres
DB_USER=postgres
DB_PASSWORD=votre_mot_de_passe_supabase
JWT_SECRET=votre_jwt_secret_min_32_caracteres
NODE_ENV=production
```

### 3.4 Résultat
🎉 Votre API sera disponible: `https://goup-backend-api.vercel.app`

---

## 🔄 ÉTAPE 4: Mettre à jour les URLs

### 4.1 Dans Flutter (api_service.dart)
```dart
class ApiService {
  // Remplacer par votre URL Vercel backend
  static const String baseUrl = 'https://goup-backend-api.vercel.app/api';
  
  // Mettre à jour tous les endpoints
  static Future<Map<String, dynamic>> login(String telephone, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      body: json.encode({
        'telephone': telephone,
        'password': password,
      }),
      headers: {'Content-Type': 'application/json'},
    );
    // ...
  }
}
```

### 4.2 Rebuild et redéployer le frontend
```bash
cd goup_app
flutter build web --release --base-href "/"
git add .
git commit -m "Update API URL"
git push origin main
# Vercel déploie automatiquement
```

---

## 🧪 ÉTAPE 5: Tests

### 5.1 Tester l'API
```bash
# Health check
curl https://goup-backend-api.vercel.app/health

# Documentation Swagger
# Ouvrir: https://goup-backend-api.vercel.app/api-docs
```

### 5.2 Tester le frontend
- Ouvrir: `https://goup-app-web.vercel.app`
- Tester l'inscription
- Tester la connexion
- Tester la création de groupe

---

## 📊 Coûts (Gratuit)

### Vercel (Hobby Free)
- Frontend: 100GB bande passante/mois
- Backend: 100k requêtes/mois
- Durée: 30s max par fonction
- Custom domain: Non inclus

### Supabase (Free)
- Base de données: 500MB
- Connexions: 60 simultanées
- Bande passante: 2GB/mois
- Backups: 7 jours

---

## 🔄 Mises à jour

### Pour mettre à jour le code:
```bash
# Frontend
cd goup_app
git add .
git commit -m "Update feature"
git push origin main

# Backend
cd goup-backend
git add .
git commit -m "Update API"
git push origin main
```

Vercel déploie automatiquement à chaque push sur `main`.

---

## 🐛 Dépannage

### Problèmes courants:

1. **CORS Error**
   ```
   Solution: Ajouter dans le backend
   app.use(cors({ origin: 'https://goup-app-web.vercel.app' }));
   ```

2. **Database Connection Failed**
   ```
   Solution: Vérifier les variables d'environnement dans Vercel
   ```

3. **Build Failed**
   ```
   Solution: Vérifier que le build fonctionne localement
   flutter build web --release --base-href "/"
   ```

4. **API Not Responding**
   ```
   Solution: Vérifier les logs Vercel Functions
   ```

---

## 📞 Support

- **Vercel Dashboard**: https://vercel.com/dashboard
- **Supabase Dashboard**: https://app.supabase.com
- **GitHub Repos**: https://github.com/votre-username

---

## 🎉 Félicitations !

Votre application GO'UP est maintenant en production:
- 🌐 Frontend: `https://goup-app-web.vercel.app`
- 🔧 Backend API: `https://goup-backend-api.vercel.app`
- 🗄️ Database: Supabase PostgreSQL
- 📚 Documentation: `https://goup-backend-api.vercel.app/api-docs`

Les utilisateurs peuvent maintenant accéder à votre application de tontine depuis n'importe où dans le monde !
