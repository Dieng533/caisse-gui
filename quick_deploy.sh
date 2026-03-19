#!/bin/bash

echo "⚡ Déploiement Rapide - GO'UP Tontine"
echo "=================================="

# Couleurs pour une meilleure lisibilité
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo ""
echo -e "${YELLOW}📋 Étapes du déploiement:${NC}"
echo "1. 🗄️  Base de données sur Render"
echo "2. 🚀  Frontend sur Vercel"
echo "3. 🔧  Backend sur Vercel"
echo ""

# Étape 1: Instructions pour Render
echo -e "${YELLOW}🗄️  ÉTAPE 1: Base de Données Render${NC}"
echo "----------------------------------------"
echo "1. Allez sur https://render.com"
echo "2. Créez un compte et connectez-vous"
echo "3. Créez un nouveau projet 'goup-tontine'"
echo "4. Ajoutez une base de données PostgreSQL:"
echo "   • Name: goup-database"
echo "   • Database: goup_db"
echo "   • User: goup_user"
echo ""
echo "5. Une fois créée, copiez les informations de connexion"
echo ""

read -p "Appuyez sur Entrée une fois la base de données créée sur Render..."

# Demander les informations de la base de données
echo -e "${YELLOW}📝 Entrez les informations de la base de données Render:${NC}"
read -p "DB_HOST (ex: goup-database.render.com): " DB_HOST
read -p "DB_PASSWORD (mot de passe généré par Render): " DB_PASSWORD

# Mettre à jour le fichier .env.render
echo "📝 Mise à jour de la configuration..."
sed -i "s/votre-db-name.render.com/$DB_HOST/g" goup_backend/.env.render
sed -i "s/votre_password_render/$DB_PASSWORD/g" goup_backend/.env.render

echo "✅ Configuration mise à jour dans goup_backend/.env.render"
echo ""

# Étape 2: Déploiement Frontend
echo -e "${YELLOW}🚀 ÉTAPE 2: Déploiement Frontend sur Vercel${NC}"
echo "----------------------------------------------"

read -p "Voulez-vous déployer le frontend maintenant? (y/n): " deploy_frontend

if [[ $deploy_frontend == "y" || $deploy_frontend == "Y" ]]; then
    echo "🔨 Build Flutter Web..."
    cd goup_app
    flutter clean
    flutter pub get
    flutter build web --release --base-href "/"
    
    if [ $? -eq 0 ]; then
        echo "✅ Build réussi"
        echo "🚀 Déploiement sur Vercel..."
        
        # Vérifier si Vercel CLI est installé
        if ! command -v vercel &> /dev/null; then
            echo "📦 Installation de Vercel CLI..."
            npm install -g vercel
        fi
        
        # Déploiement
        vercel login
        vercel --prod
        
        echo "✅ Frontend déployé!"
        echo "📝 Copiez lURL fournie pour la configuration CORS"
    else
        echo -e "${RED}❌ Erreur lors du build${NC}"
        exit 1
    fi
else
    echo "⏭️  Étape du frontend ignorée"
fi

cd ..

# Étape 3: Configuration finale
echo ""
echo -e "${YELLOW}🔧 ÉTAPE 3: Configuration Finale${NC}"
echo "------------------------------------"

read -p "Entrez lURL de votre frontend Vercel (ex: https://goup-app.vercel.app): " FRONTEND_URL

# Mettre à jour CORS dans le backend
sed -i "s|https://votre-app.vercel.app|$FRONTEND_URL|g" goup_backend/.env.render

echo "✅ CORS configuré pour: $FRONTEND_URL"
echo ""

# Résumé
echo -e "${GREEN}🎉 DÉPLOIEMENT TERMINÉ!${NC}"
echo "========================"
echo "🗄️  Base de données: Render PostgreSQL"
echo "🚀  Frontend: Vercel"
echo "📝  Configuration: goup_backend/.env.render"
echo ""
echo "📋 Prochaines étapes:"
echo "1. Testez la connexion à la base de données"
echo "2. Déployez le backend si nécessaire"
echo "3. Testez lapplication complète"
echo ""
echo -e "${GREEN}🌐 Votre application GOUP est presque prête!${NC}"
