#!/bin/bash

# Script d'installation pour Render
# Structure: /opt/render/project/src/goup-backend/

echo "🔧 Installation depuis src/goup-backend/ - Redirection vers la racine"
echo "=========================================================="

# Remonter de 3 niveaux pour atteindre la racine
cd ../../../

# Vérifier si package.json existe à la racine
if [ -f "package.json" ]; then
    echo "✅ package.json trouvé à la racine"
    echo "📦 Installation des dépendances..."
    npm install
    echo "✅ Dépendances installées avec succès"
else
    echo "❌ package.json non trouvé à la racine"
    echo "📂 Contenu du répertoire actuel:"
    ls -la
    exit 1
fi

echo "🎉 Installation terminée !"
