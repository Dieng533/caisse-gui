// Fichier de secours pour Render
// Ce fichier remplace l'ancien app.js et force l'utilisation du render-server

// Forcer la configuration Render AVANT tout autre chose
require('../force-render-config');

console.log('🔄 Redirection vers render-server.js...');
console.log('⚠️ L\'ancien app.js a été remplacé pour corriger le problème de connexion');

// Forcer l'utilisation du render-server
try {
  require('./render-server.js');
} catch (error) {
  console.error('❌ Erreur avec render-server.js:', error.message);
  console.log('🔄 Tentative avec le serveur simple...');
  
  try {
    require('./simple-server.js');
  } catch (simpleError) {
    console.error('❌ Erreur avec le serveur simple:', simpleError.message);
    process.exit(1);
  }
}
