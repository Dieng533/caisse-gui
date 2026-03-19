# 🚀 Guide Déploiement Render - GO'UP Tontine

## 📋 Vue d'ensemble

Ce guide explique comment déployer l'application GO'UP sur Render avec:
- 🗄️ **Base de données**: Neon PostgreSQL
- 🔧 **Backend**: Node.js sur Render
- 🌐 **Frontend**: Flutter Web sur Vercel

---

## 🗄️ ÉTAPE 1: Configurer Neon PostgreSQL

### 1.1 Créer un compte Neon
1. Allez sur [neon.tech](https://neon.tech)
2. Créez un compte avec GitHub/GitLab
3. Créez un nouveau projet "goup-database"

### 1.2 Obtenir la chaîne de connexion
Dans le dashboard Neon → Connection Details:
```
postgresql://neondb_owner:npg_G6qirPJnWdC9@ep-odd-violet-alakf85i-pooler.c-3.eu-central-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require
```

### 1.3 Créer les tables
1. Allez dans Neon Dashboard → SQL Editor
2. Copiez-collez le contenu de `neon_tables.sql`
3. Exécutez le script

### 1.4 Vérifier les données
Le script crée automatiquement:
- 👤 Admin: téléphone=7700000000, mot de passe=admin123
- 👤 Test: téléphone=775335720, mot de passe=1234
- 🏆 Groupes avec codes: ABC12345, DEF67890, GHI11111

---

## 🔧 ÉTAPE 2: Déployer le Backend sur Render

### 2.1 Préparer le repository GitHub
```bash
cd goup-backend
git init
git add .
git commit -m "Backend GOUP prêt pour Render"
git branch -M main
git remote add origin https://github.com/votre-username/goup-backend-render.git
git push -u origin main
```

### 2.2 Créer le service Render
1. Allez sur [render.com](https://render.com)
2. Connectez-vous avec GitHub
3. Cliquez "New" → "Web Service"
4. Sélectionnez le repository `goup-backend-render`
5. Configuration:
   - **Name**: goup-backend-api
   - **Region**: Europe (Frankfurt)
   - **Runtime**: Node
   - **Build Command**: `npm install`
   - **Start Command**: `node src/render-server.js`

### 2.3 Configurer les variables d'environnement
Dans Render Dashboard → Environment Variables:

| Key | Value |
|-----|-------|
| `DB_URL` | `postgresql://neondb_owner:npg_G6qirPJnWdC9@ep-odd-violet-alakf85i-pooler.c-3.eu-central-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require` |
| `JWT_SECRET` | `goup_secret_key` |
| `NODE_ENV` | `production` |

### 2.4 Déployer
Cliquez "Create Web Service". Render va automatiquement:
- Installer les dépendances
- Démarrer le serveur
- Tester la connexion à la base de données
- Assigner une URL: `https://goup-backend-api.onrender.com`

---

## 🌐 ÉTAPE 3: Déployer le Frontend sur Vercel

### 3.1 Mettre à jour l'URL de l'API
Dans `goup_app/lib/services/api_service.dart`:
```dart
class ApiService {
  static const String baseUrl = "https://goup-backend-api.onrender.com/api";
}
```

### 3.2 Build et déploiement
```bash
cd goup_app
flutter build web --release --base-href "/"

# Installer Vercel CLI
npm install -g vercel

# Déployer
vercel --prod
```

### 3.3 Configuration Vercel
- **Framework**: Flutter
- **Build Command**: `flutter build web --release --base-href "/"`
- **Output Directory**: `build/web`

---

## 🧪 ÉTAPE 4: Tests

### 4.1 Tester le backend
```bash
# Health check
curl https://goup-backend-api.onrender.com/health

# Groupes publics
curl https://goup-backend-api.onrender.com/api/groupes/public

# Vérifier code d'invitation
curl -X POST https://goup-backend-api.onrender.com/api/groupes/verify-code \
  -H "Content-Type: application/json" \
  -d '{"inviteCode": "ABC12345"}'
```

### 4.2 Tester le frontend
- Ouvrir: `https://votre-app.vercel.app`
- Tester avec les identifiants de test

---

## 📊 Coûts (Gratuit)

### Render (Free Tier)
- 🔧 **Web Service**: 750h/mois (suffisant pour 24/7)
- 🗄️ **Base de données**: Externe (Neon)
- 🌐 **SSL**: Inclus
- 🔄 **Auto-déploiement**: Inclus
- 💰 **Coût**: 0€/mois

### Neon (Free Tier)
- 🗄️ **Base de données**: 3GB
- 🔄 **Backups**: Automatiques
- 🌐 **SSL**: Inclus
- ⚡ **Performance**: Rapide
- 💰 **Coût**: 0€/mois

### Vercel (Hobby Free)
- 🌐 **Frontend**: 100GB bande passante/mois
- 🔄 **Builds**: Illimités
- 🌍 **CDN**: Global
- 💰 **Coût**: 0€/mois

---

## 🔧 Configuration Avancée

### 4.1 Domaine personnalisé
Dans Render Dashboard → Custom Domains:
```bash
# Ajouter votre domaine
api.votredomaine.com
```

### 4.2 Monitoring
Render fournit automatiquement:
- 📊 **Logs**: En temps réel
- 📈 **Métriques**: CPU, mémoire
- 🔔 **Alertes**: Erreurs, downtime
- 📝 **Events**: Déploiements

### 4.3 Sécurité
- 🔐 **SSL/TLS**: Automatique
- 🛡️ **Firewall**: Intégré
- 🔒 **Variables**: Chiffrées
- 🚫 **CORS**: Configuré

---

## 🔄 Déploiement Continu

### GitHub → Render
Chaque push sur `main` déclenche automatiquement:
1. 📦 Installation des dépendances
2. 🏗️ Build du projet
3. 🧪 Tests de santé
4. 🚀 Déploiement progressif
5. ✅ Validation

### Workflow
```bash
# Modifier le code
git add .
git commit -m "Update API endpoint"
git push origin main
# Render déploie automatiquement
```

---

## 🐛 Dépannage

### Problèmes courants:

1. **Connexion DB refusée**
   ```
   Solution: Vérifier DB_URL dans les variables d'environnement
   ```

2. **Timeout au démarrage**
   ```
   Solution: Optimiser les requêtes SQL, ajouter des indexes
   ```

3. **CORS Error**
   ```
   Solution: Ajouter l'URL du frontend dans les CORS headers
   ```

4. **Build échoue**
   ```
   Solution: Vérifier package.json et node version
   ```

---

## 📞 Support

- **Render Dashboard**: https://dashboard.render.com
- **Neon Dashboard**: https://console.neon.tech
- **Vercel Dashboard**: https://vercel.com/dashboard
- **Documentation**: https://render.com/docs

---

## 🎉 Résultat Final

🌐 **Application déployée:**
- Backend: `https://goup-backend-api.onrender.com`
- Frontend: `https://votre-app.vercel.app`
- Database: Neon PostgreSQL
- Monitoring: Render Dashboard

📋 **Identifiants de test:**
- Admin: 7700000000 / admin123
- User: 775335720 / 1234
- Code invitation: ABC12345

🚀 **Votre application GO'UP est maintenant en production mondiale !**

---

## 📝 Checklist

- [ ] Base de données Neon créée
- [ ] Tables SQL exécutées
- [ ] Variables d'environnement configurées
- [ ] Backend déployé sur Render
- [ ] Frontend déployé sur Vercel
- [ ] Tests fonctionnels passés
- [ ] Monitoring configuré
- [ ] Domaine personnalisé (optionnel)
