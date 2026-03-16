#!/bin/bash

echo "🔍 Vérification du déploiement..."

# Vérifier si le build existe
if [ -d "build/web" ]; then
    echo "✅ Build Flutter Web trouvé"
    echo "📁 Fichiers générés:"
    ls -la build/web/
else
    echo "❌ Build Flutter Web non trouvé"
    echo "🔨 Lancez: flutter build web --release --base-href '/'"
    exit 1
fi

# Vérifier les fichiers essentiels
essential_files=("index.html" "main.dart.js" "flutter.js" "assets")

for file in "${essential_files[@]}"; do
    if [ -f "build/web/$file" ]; then
        echo "✅ $file trouvé"
    else
        echo "❌ $file manquant"
    fi
done

echo ""
echo "🚀 Prêt pour déploiement sur Vercel !"
echo "📝 Étapes suivantes:"
echo "1. Créer un repository GitHub"
echo "2. Connecter à Vercel"
echo "3. Importer le repository"
echo "4. Configurer les variables d'environnement"
echo "5. Déployer !"
