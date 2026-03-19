// Script pour forcer la configuration Render
// Exécuté avant tout autre chose

// Forcer les variables d'environnement
process.env.DB_URL = process.env.DB_URL || 'postgresql://neondb_owner:npg_G6qirPJnWdC9@ep-odd-violet-alakf85i-pooler.c-3.eu-central-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require';
process.env.JWT_SECRET = process.env.JWT_SECRET || 'goup_secret_key';
process.env.NODE_ENV = process.env.NODE_ENV || 'production';
process.env.PORT = process.env.PORT || '5000';

// Désactiver les anciennes variables de connexion locale
delete process.env.DB_HOST;
delete process.env.DB_PORT;
delete process.env.DB_NAME;
delete process.env.DB_USER;
delete process.env.DB_PASSWORD;

console.log('🔧 Configuration Render forcée:');
console.log(`📊 DB_URL: ${process.env.DB_URL ? 'Défini (Neon)' : 'Non défini'}`);
console.log(`🔐 JWT_SECRET: ${process.env.JWT_SECRET ? 'Défini' : 'Non défini'}`);
console.log(`🌍 NODE_ENV: ${process.env.NODE_ENV}`);
console.log(`📊 PORT: ${process.env.PORT}`);
console.log('');

// Exporter pour utilisation
module.exports = {
  forceRenderConfig: true
};
