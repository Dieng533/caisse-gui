#!/bin/bash

echo "🚀 Build Flutter Web pour Vercel..."

# Nettoyer le build précédent
flutter clean

# Obtenir les dépendances
flutter pub get

# Build pour le web avec base URL pour Vercel
flutter build web --release --web-renderer canvaskit --base-href "/"

echo "✅ Build terminé !"
echo "📁 Le build est dans le dossier build/web"
echo "🌐 Prêt pour déploiement sur Vercel"
