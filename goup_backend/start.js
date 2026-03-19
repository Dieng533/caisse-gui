// Point d'entrée principal pour Render
// Force l'utilisation du render-server.js

console.log('🚀 Démarrage du serveur GOUP pour Render...');
console.log('📁 Fichier: src/render-server.js');

try {
  require('./src/render-server.js');
} catch (error) {
  console.error('❌ Erreur lors du démarrage:', error.message);
  console.log('🔧 Tentative avec le serveur simple...');
  
  try {
    require('./src/simple-server.js');
  } catch (simpleError) {
    console.error('❌ Erreur avec le serveur simple:', simpleError.message);
    process.exit(1);
  }
}
