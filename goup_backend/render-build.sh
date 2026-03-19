#!/bin/bash

# Script de build pour Render
# Corrige le problème de chemin de package.json

echo "🔧 Build Render - GO'UP Backend"
echo "============================="

# Vérifier si package.json existe à la racine
if [ -f "package.json" ]; then
    echo "✅ package.json trouvé à la racine"
    echo "📦 Installation des dépendances..."
    npm install
    echo "✅ Dépendances installées"
else
    echo "❌ package.json non trouvé à la racine"
    echo "📂 Contenu du répertoire actuel:"
    ls -la
    exit 1
fi

# Vérifier si le dossier src existe
if [ -d "src" ]; then
    echo "✅ Dossier src trouvé"
    echo "📂 Contenu du dossier src:"
    ls -la src/
else
    echo "❌ Dossier src non trouvé"
    exit 1
fi

echo "🎉 Build terminé avec succès !"
