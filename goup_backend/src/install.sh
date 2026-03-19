#!/bin/bash

# Script d'installation pour Render
# Redirige vers la racine pour le vrai package.json

echo "🔧 Installation depuis src/ - Redirection vers la racine"
echo "=================================================="

# Remonter à la racine
cd ..

# Vérifier si package.json existe
if [ -f "package.json" ]; then
    echo "✅ package.json trouvé à la racine"
    echo "📦 Installation des dépendances..."
    npm install
    echo "✅ Dépendances installées avec succès"
else
    echo "❌ package.json non trouvé à la racine"
    exit 1
fi

echo "🎉 Installation terminée !"
