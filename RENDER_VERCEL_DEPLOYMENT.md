# 🚀 Déploiement GO'UP - Render + Vercel (Ligne de Commande)

## 📋 Vue d'ensemble

Ce guide explique comment déployer l'application GO'UP avec:
- 🗄️ **Base de données**: Render PostgreSQL
- 🌐 **Frontend**: Vercel (Flutter Web)
- 🔧 **Backend**: Vercel Serverless Functions

---

## 🗄️ ÉTAPE 1: Base de Données sur Render

### 1.1 Créer le compte et projet
```bash
# 1. Allez sur https://render.com
# 2. Créez un compte avec GitHub/GitLab
# 3. Créez un nouveau projet "goup-tontine"
```

### 1.2 Créer la base de données
```bash
# Dashboard → New → PostgreSQL
# Configuration:
# • Name: goup-database
# • Database Name: goup_db
# • User: goup_user
# • Region: Europe West (Paris)
# • PostgreSQL Version: 15
# • Instance Type: Free
```

### 1.3 Attendre le déploiement
- ⏱️ Temps: 2-3 minutes
- 📊 Status: "Live" quand prêt

### 1.4 Récupérer les informations
```bash
# Dans Render Dashboard → Database → Connection
DB_HOST=votre-db-name.render.com
DB_PORT=5432
DB_NAME=goup_db
DB_USER=goup_user
DB_PASSWORD=password_automatique
```

### 1.5 Créer les tables
```bash
# 1. Allez dans Render Dashboard → Database → Query
# 2. Copiez-collez le contenu de: create_render_tables.sql
# 3. Cliquez "Run"
```

---

## 🚀 ÉTAPE 2: Déploiement Frontend sur Vercel

### 2.1 Installation Vercel CLI
```bash
npm install -g vercel
```

### 2.2 Build Flutter Web
```bash
cd goup_app
flutter clean
flutter pub get
flutter build web --release --base-href "/"
```

### 2.3 Déploiement avec Vercel CLI
```bash
# Se connecter à Vercel
vercel login

# Déployer
vercel --prod

# Répondre aux questions:
# ? Set up and deploy "~/goup_app"? [Y/n] y
# ? Which scope do you want to deploy to? (votre-compte)
# ? Link to existing project? [y/N] n
# ? What's your project's name? goup-app
# ? In which directory is your code located? ./
# ? Want to override the settings? [y/N] n
```

### 2.4 Configuration automatique
Vercel détectera automatiquement Flutter et configurera:
- **Build Command**: `flutter build web --release --base-href "/"`
- **Output Directory**: `build/web`
- **Install Command**: `flutter pub get`

---

## 🔧 ÉTAPE 3: Configuration Backend

### 3.1 Mettre à jour les variables d'environnement
```bash
# Éditer goup_backend/.env.render
DB_HOST=votre-db-name.render.com
DB_PASSWORD=votre_password_render
JWT_SECRET=votre_jwt_secret_securise
```

### 3.2 Tester la connexion
```bash
cd goup_backend
cp ../.env.render .env
node ../test_render_connection.js
```

---

## 📱 ÉTAPE 4: Mettre à jour Flutter

### 4.1 Mettre à jour l'URL de l'API
```dart
// Dans lib/services/api_service.dart
class ApiService {
  static const String baseUrl = 'https://votre-backend.onrender.com/api';
}
```

### 4.2 Rebuild et redéployer
```bash
cd goup_app
flutter build web --release --base-href "/"
vercel --prod
```

---

## 🧪 ÉTAPE 5: Tests

### 5.1 Tester la base de données
```bash
node test_render_connection.js
```

### 5.2 Tester l'API
```bash
# Health check
curl https://votre-backend.onrender.com/health

# Documentation
# Ouvrir: https://votre-backend.onrender.com/api-docs
```

### 5.3 Tester le frontend
- Ouvrir: `https://goup-app.vercel.app`
- Tester inscription/connexion
- Tester création de groupe

---

## 📊 Coûts (Gratuit)

### Render (Free Tier)
- 🗄️ **Base de données**: 256MB RAM, 10GB storage
- 🔄 **Backups**: Automatiques quotidiens
- 🌐 **SSL**: Inclus
- ⏱️ **Uptime**: 99.9%
- 💰 **Coût**: 0€/mois

### Vercel (Hobby Free)
- 🌐 **Frontend**: 100GB bande passante/mois
- 🔧 **Functions**: 100k requêtes/mois
- ⏱️ **Durée**: 30s max par fonction
- 🌍 **CDN**: Global
- 💰 **Coût**: 0€/mois

---

## 🔄 Déploiement Automatisé

### Script de déploiement rapide
```bash
# Exécuter le script interactif
chmod +x quick_deploy.sh
./quick_deploy.sh
```

### Déploiement frontend seulement
```bash
chmod +x deploy_vercel_frontend.sh
./deploy_vercel_frontend.sh
```

---

## 🐛 Dépannage

### Problèmes courants:

1. **Connexion DB refusée**
   ```bash
   # Vérifier les identifiants dans .env.render
   # Vérifier que la DB est "Live" sur Render
   ```

2. **Build Flutter échoue**
   ```bash
   flutter clean
   flutter pub get
   flutter doctor
   ```

3. **CORS Error**
   ```bash
   # Mettre à jour CORS_ORIGIN dans .env.render
   CORS_ORIGIN=https://votre-app.vercel.app
   ```

4. **Vercel timeout**
   ```bash
   # Vérifier que le build ne dépasse pas 60s
   # Optimiser les assets Flutter
   ```

---

## 📞 Support

- **Render Dashboard**: https://dashboard.render.com
- **Vercel Dashboard**: https://vercel.com/dashboard
- **Documentation**: 
  - Render: https://render.com/docs
  - Vercel: https://vercel.com/docs

---

## 🎉 Résultat Final

🌐 **Application déployée:**
- Frontend: `https://goup-app.vercel.app`
- Backend: `https://votre-backend.onrender.com`
- Database: PostgreSQL sur Render
- Documentation: `https://votre-backend.onrender.com/api-docs`

🚀 **Votre application GO'UP est maintenant en production mondiale !**
