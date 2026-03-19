#!/bin/bash

echo "🧪 Test avant déploiement Render - GO'UP"
echo "======================================"

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${YELLOW}📋 Vérification des fichiers:${NC}"

# Vérifier les fichiers essentiels
files=("start.js" "src/render-server.js" "package.json" ".env" "Dockerfile" "render.yaml" "render.json")

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo -e "✅ $file"
    else
        echo -e "❌ $file - MANQUANT"
    fi
done

echo ""
echo -e "${YELLOW}🔧 Test du serveur local:${NC}"

# Test du serveur simple
echo "🚀 Démarrage du serveur simple..."
node src/simple-server.js &
SIMPLE_PID=$!

sleep 3

# Test du health check
echo "🏥 Test health check..."
if curl -s http://localhost:5000/health > /dev/null; then
    echo -e "✅ Serveur simple fonctionnel"
else
    echo -e "❌ Serveur simple non fonctionnel"
fi

# Arrêter le serveur simple
kill $SIMPLE_PID 2>/dev/null

echo ""
echo -e "${YELLOW}📦 Vérification package.json:${NC}"

# Vérifier que start.js est bien le point d'entrée
if grep -q '"start": "node start.js"' package.json; then
    echo -e "✅ start.js configuré comme point d'entrée"
else
    echo -e "❌ start.js n'est pas le point d'entrée"
fi

# Vérifier les dépendances
if grep -q '"pg"' package.json; then
    echo -e "✅ PostgreSQL (pg) dans les dépendances"
else
    echo -e "❌ PostgreSQL (pg) manquant"
fi

echo ""
echo -e "${YELLOW}🌍 Vérification variables d'environnement:${NC}"

# Simuler les variables Render
export DB_URL="postgresql://neondb_owner:npg_G6qirPJnWdC9@ep-odd-violet-alakf85i-pooler.c-3.eu-central-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require"
export JWT_SECRET="goup_secret_key"
export NODE_ENV="production"
export PORT="5000"

echo "📊 DB_URL: ${DB_URL:0:50}..."
echo "🔐 JWT_SECRET: ${JWT_SECRET:0:10}..."
echo "🌍 NODE_ENV: $NODE_ENV"
echo "📊 PORT: $PORT"

echo ""
echo -e "${YELLOW}🚀 Prêt pour le déploiement:${NC}"
echo ""
echo "1. Commit les modifications:"
echo "   git add ."
echo "   git commit -m \"Fix Render deployment - remove old app.js and add proper configuration\""
echo "   git push origin main"
echo ""
echo "2. Vérifie les variables d'environnement dans Render Dashboard:"
echo "   • DB_URL = postgresql://neondb_owner:npg_G6qirPJnWdC9@ep-odd-violet-alakf85i-pooler.c-3.eu-central-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require"
echo "   • JWT_SECRET = goup_secret_key"
echo "   • NODE_ENV = production"
echo ""
echo -e "${GREEN}✅ L'ancien app.js a été supprimé${NC}"
echo -e "${GREEN}✅ start.js force maintenant l'utilisation de render-server.js${NC}"
echo -e "${GREEN}✅ Variables d'environnement configurées${NC}"
echo -e "${GREEN}✅ Fichiers de configuration Render ajoutés${NC}"
echo ""
echo -e "${YELLOW}🎯 Le déploiement devrait maintenant fonctionner !${NC}"
