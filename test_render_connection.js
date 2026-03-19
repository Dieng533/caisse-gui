// 🧪 Script pour tester la connexion à la base de données Render
// Exécuter avec: node test_render_connection.js

const { Pool } = require('pg');

// Configuration de la base de données
const pool = new Pool({
  host: process.env.DB_HOST || 'votre-db-name.render.com',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'goup_db',
  user: process.env.DB_USER || 'goup_user',
  password: process.env.DB_PASSWORD || 'votre_password',
  ssl: {
    rejectUnauthorized: false // Render nécessite SSL
  }
});

async function testConnection() {
  console.log('🧪 Test de connexion à la base de données Render...');
  console.log('================================================');
  
  try {
    // Test de connexion
    const client = await pool.connect();
    console.log('✅ Connexion réussie à la base de données!');
    
    // Vérifier les tables
    const result = await client.query(`
      SELECT table_name, table_type 
      FROM information_schema.tables 
      WHERE table_schema = 'public'
      ORDER BY table_name
    `);
    
    console.log('\n📊 Tables trouvées:');
    console.log('-------------------');
    result.rows.forEach(row => {
      console.log(`• ${row.table_name} (${row.table_type})`);
    });
    
    // Vérifier les utilisateurs
    const userCount = await client.query('SELECT COUNT(*) as count FROM "Users"');
    console.log(`\n👥 Nombre d'utilisateurs: ${userCount.rows[0].count}`);
    
    // Vérifier les groupes
    const groupCount = await client.query('SELECT COUNT(*) as count FROM "Groupes"');
    console.log(`🏆 Nombre de groupes: ${groupCount.rows[0].count}`);
    
    client.release();
    console.log('\n🎉 Test terminé avec succès!');
    
  } catch (err) {
    console.error('❌ Erreur de connexion:', err.message);
    console.error('\n🔧 Solutions possibles:');
    console.error('1. Vérifiez les identifiants dans .env.render');
    console.error('2. Vérifiez que la base de données est démarrée sur Render');
    console.error('3. Vérifiez que SSL est activé');
    process.exit(1);
  } finally {
    await pool.end();
  }
}

// Exécuter le test
testConnection();
