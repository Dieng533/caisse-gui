# 🚀 Déploiement GO'UP - Guide Complet

## 📋 Vue d'ensemble

Ce guide explique comment déployer l'application Flutter Web et le backend Node.js sur Vercel avec une base de données PostgreSQL gratuite.

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Flutter Web   │───▶│   Vercel App   │───▶│   PostgreSQL    │
│   (Frontend)    │    │  (Serverless)   │    │   (Supabase)   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 📦 Étape 1: Préparer Flutter Web

### 1.1 Build pour le web
```bash
cd goup_app
flutter clean
flutter pub get
flutter build web --release --web-renderer canvaskit --base-href "/"
```

### 1.2 Configuration Vercel
Le fichier `vercel.json` est déjà configuré pour le déploiement.

## 🔧 Étape 2: Préparer le Backend

### 2.1 Configuration de la base de données
Créer un compte sur [Supabase](https://supabase.com) ou [Neon.tech](https://neon.tech):

1. Créer un nouveau projet
2. Obtenir la chaîne de connexion PostgreSQL
3. Créer les tables avec le schéma existant

### 2.2 Variables d'environnement
Dans Vercel, ajouter ces variables d'environnement:

```env
DB_HOST=votre_host_supabase
DB_PORT=5432
DB_NAME=votre_db_name
DB_USER=votre_user
DB_PASSWORD=votre_password
JWT_SECRET=votre_jwt_secret_securise
NODE_ENV=production
```

## 🌐 Étape 3: Déploiement sur Vercel

### 3.1 Déployer le Frontend (Flutter Web)

1. **Créer un repository GitHub** pour le frontend
2. **Connecter à Vercel**:
   - Aller sur [vercel.com](https://vercel.com)
   - Importer le repository GitHub
   - Vercel détectera automatiquement Flutter
3. **Configuration**:
   - Build Command: `flutter build web --release`
   - Output Directory: `build/web`
   - Install Command: `flutter pub get`

### 3.2 Déployer le Backend (API)

1. **Créer un repository GitHub** pour le backend
2. **Connecter à Vercel**:
   - Importer le repository
   - Vercel détectera Node.js
3. **Configuration**:
   - Build Command: `npm install`
   - Output Directory: `.`
   - Install Command: `npm install`

## 🗄️ Étape 4: Configuration PostgreSQL (Supabase)

### 4.1 Créer les tables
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

### 4.2 Activer Row Level Security (RLS)
```sql
-- Activer RLS
ALTER TABLE Users ENABLE ROW LEVEL SECURITY;
ALTER TABLE Groupes ENABLE ROW LEVEL SECURITY;
ALTER TABLE Membres ENABLE ROW LEVEL SECURITY;

-- Politiques de sécurité
CREATE POLICY "Users can view own profile" ON Users
    FOR SELECT USING (auth.uid()::text = id::text);
```

## 🔗 Étape 5: Mettre à jour les URLs

### 5.1 Dans Flutter (api_service.dart)
```dart
class ApiService {
  static const String baseUrl = 'https://votre-backend.vercel.app/api';
  
  // Mettre à jour les URLs des endpoints
  static Future<Map<String, dynamic>> login(String telephone, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      // ...
    );
  }
}
```

### 5.2 Dans le Backend
Les URLs seront automatiquement configurées par Vercel.

## 🧪 Étape 6: Tests

### 6.1 Tester l'API
```bash
# Health check
curl https://votre-backend.vercel.app/health

# Documentation Swagger
# Ouvrir: https://votre-backend.vercel.app/api-docs
```

### 6.2 Tester le Frontend
- Ouvrir: `https://votre-frontend.vercel.app`
- Tester toutes les fonctionnalités
- Vérifier la console pour les erreurs

## 📊 Coûts

### Vercel (Gratuit)
- **Frontend**: 100GB bande passante/mois
- **Backend**: 100k invocations/mois
- **Durée**: 30s max par fonction

### Supabase (Gratuit)
- **Base de données**: 500MB
- **Connexions**: 60 simultanées
- **Bande passante**: 2GB/mois

## 🔄 Mises à jour

### Pour mettre à jour le frontend:
```bash
git add .
git commit -m "Update frontend"
git push origin main
# Vercel déploie automatiquement
```

### Pour mettre à jour le backend:
```bash
git add .
git commit -m "Update backend"
git push origin main
# Vercel déploie automatiquement
```

## 🐛 Dépannage

### Problèmes courants:
1. **CORS**: Vérifier la configuration CORS dans le backend
2. **Variables d'environnement**: S'assurer qu'elles sont correctement configurées dans Vercel
3. **Connexion DB**: Vérifier la chaîne de connexion PostgreSQL
4. **Build Flutter**: S'assurer que `flutter build web` fonctionne localement

### Logs:
- **Frontend**: Vercel Dashboard → Functions → Logs
- **Backend**: Vercel Dashboard → Functions → Logs
- **Database**: Supabase Dashboard → Logs

## 📞 Support

- **Vercel**: https://vercel.com/support
- **Supabase**: https://supabase.com/support
- **Flutter**: https://flutter.dev/docs/get-started/install

---

🎉 **Félicitations !** Votre application GO'UP est maintenant en production.
