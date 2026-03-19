#!/bin/bash

echo "🚀 Déploiement Frontend Flutter Web sur Vercel"

# Vérifier si Vercel CLI est installé
if ! command -v vercel &> /dev/null; then
    echo "📦 Installation de Vercel CLI..."
    npm install -g vercel
fi

# Aller dans le dossier du frontend
cd goup_app

# Vérifier si le build existe
if [ ! -d "build/web" ]; then
    echo "🔨 Build Flutter Web en cours..."
    flutter clean
    flutter pub get
    flutter build web --release --base-href "/"
    
    if [ $? -ne 0 ]; then
        echo "❌ Erreur lors du build Flutter"
        exit 1
    fi
    
    echo "✅ Build Flutter terminé"
fi

echo "📂 Fichiers du build:"
ls -la build/web/

# Se connecter à Vercel (si nécessaire)
echo "🔐 Connexion à Vercel..."
vercel login

# Déployer sur Vercel
echo "🚀 Déploiement sur Vercel..."
echo "📋 Configuration:"
echo "   • Framework: Flutter"
echo "   • Build Command: flutter build web --release --base-href '/'"
echo "   • Output Directory: build/web"
echo ""

# Déploiement interactif
vercel --prod

echo ""
echo "✅ Déploiement terminé !"
echo "🌐 Votre application est disponible sur lURL fournie par Vercel"
echo "📝 Copiez cette URL pour la configuration du backend"
