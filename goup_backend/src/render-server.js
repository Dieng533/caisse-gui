const http = require('http');
const { Pool } = require('pg');

// Configuration depuis les variables d'environnement Render
const port = process.env.PORT || 5000;
const dbUrl = process.env.DB_URL;
const jwtSecret = process.env.JWT_SECRET;

console.log('🔧 Configuration Render:');
console.log(`📊 PORT: ${port}`);
console.log(`🔑 DB_URL: ${dbUrl ? 'Défini' : 'Non défini'}`);
console.log(`🔐 JWT_SECRET: ${jwtSecret ? 'Défini' : 'Non défini'}`);
console.log(`🌍 NODE_ENV: ${process.env.NODE_ENV || 'development'}`);
console.log('');

if (!dbUrl) {
  console.error('❌ DB_URL non défini dans les variables d\'environnement');
  console.error('💡 Solution: Ajouter DB_URL dans Render Dashboard → Environment Variables');
  process.exit(1);
}

if (!jwtSecret) {
  console.error('❌ JWT_SECRET non défini dans les variables d\'environnement');
  console.error('💡 Solution: Ajouter JWT_SECRET dans Render Dashboard → Environment Variables');
  process.exit(1);
}

// Configuration PostgreSQL pour Render
const pool = new Pool({
  connectionString: dbUrl,
  ssl: {
    rejectUnauthorized: false
  }
});

// Test de connexion à la base de données
async function testDatabaseConnection() {
  try {
    const client = await pool.connect();
    console.log('✅ Connexion à la base de données Render réussie');
    client.release();
  } catch (err) {
    console.error('❌ Erreur de connexion à la base de données:', err.message);
    process.exit(1);
  }
}

const server = http.createServer(async (req, res) => {
  // Enable CORS
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  // Parse URL
  const url = req.url;
  const method = req.method;

  // Route principale
  if (url === '/' && method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      message: "API GO'UP - Tontine en Ligne",
      version: "1.0.0",
      status: "Render Production",
      environment: process.env.NODE_ENV || 'production',
      database: "PostgreSQL Neon",
      endpoints: {
        auth: "/api/auth",
        groupes: "/api/groupes",
        profile: "/api/profile",
        health: "/health"
      }
    }));
    return;
  }

  // Health check avec test de base de données
  if (url === '/health' && method === 'GET') {
    try {
      const client = await pool.connect();
      await client.query('SELECT NOW()');
      client.release();
      
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        status: 'OK',
        timestamp: new Date().toISOString(),
        environment: process.env.NODE_ENV || 'production',
        database: 'Connected'
      }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        status: 'ERROR',
        timestamp: new Date().toISOString(),
        database: 'Disconnected',
        error: err.message
      }));
    }
    return;
  }

  // Groupes publics (depuis la base de données)
  if (url === '/api/groupes/public' && method === 'GET') {
    try {
      const client = await pool.connect();
      const result = await client.query(`
        SELECT id, nom, "montantCotisation", frequence, "createdAt" 
        FROM "Groupes" 
        ORDER BY "createdAt" DESC
      `);
      client.release();
      
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(result.rows));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ 
        message: "Erreur lors de la récupération des groupes",
        error: err.message 
      }));
    }
    return;
  }

  // Vérifier code d'invitation (depuis la base de données)
  if (url === '/api/groupes/verify-code' && method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', async () => {
      try {
        const { inviteCode } = JSON.parse(body);
        
        if (!inviteCode) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Code d'invitation requis" }));
          return;
        }
        
        const client = await pool.connect();
        const result = await client.query(`
          SELECT id, nom, "montantCotisation", frequence 
          FROM "Groupes" 
          WHERE "inviteCode" = $1
        `, [inviteCode]);
        client.release();
        
        if (result.rows.length > 0) {
          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            valid: true,
            groupe: result.rows[0]
          }));
        } else {
          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            valid: false,
            message: "Code d'invitation invalide"
          }));
        }
      } catch (error) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ message: "JSON invalide", error: error.message }));
      }
    });
    return;
  }

  // Rejoindre un groupe (avec base de données)
  if (url === '/api/groupes/join' && method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', async () => {
      try {
        const { inviteCode, telephone } = JSON.parse(body);
        
        if (!inviteCode || !telephone) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Code d'invitation et téléphone requis" }));
          return;
        }
        
        const client = await pool.connect();
        
        // Vérifier si le groupe existe
        const groupResult = await client.query(`
          SELECT id, nom, "montantCotisation", frequence 
          FROM "Groupes" 
          WHERE "inviteCode" = $1
        `, [inviteCode]);
        
        if (groupResult.rows.length === 0) {
          client.release();
          res.writeHead(404, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Code d'invitation invalide" }));
          return;
        }
        
        // Vérifier si l'utilisateur existe
        const userResult = await client.query(`
          SELECT id, nom, prenom 
          FROM "Users" 
          WHERE telephone = $1
        `, [telephone]);
        
        if (userResult.rows.length === 0) {
          client.release();
          res.writeHead(404, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Utilisateur non trouvé" }));
          return;
        }
        
        // Vérifier si déjà membre
        const memberResult = await client.query(`
          SELECT id 
          FROM "Membres" 
          WHERE "UserId" = $1 AND "GroupeId" = $2
        `, [userResult.rows[0].id, groupResult.rows[0].id]);
        
        if (memberResult.rows.length > 0) {
          client.release();
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Vous êtes déjà membre de ce groupe" }));
          return;
        }
        
        // Ajouter comme membre
        await client.query(`
          INSERT INTO "Membres" (nom, telephone, "UserId", "GroupeId") 
          VALUES ($1, $2, $3, $4)
        `, [userResult.rows[0].nom + ' ' + userResult.rows[0].prenom, telephone, userResult.rows[0].id, groupResult.rows[0].id]);
        
        client.release();
        
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({
          message: "Vous avez rejoint le groupe avec succès",
          groupe: groupResult.rows[0],
          user: userResult.rows[0]
        }));
      } catch (error) {
        res.writeHead(500, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ message: "Erreur lors de l'inscription", error: error.message }));
      }
    });
    return;
  }

  // Login (avec base de données)
  if (url === '/api/auth/login' && method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', async () => {
      try {
        const { telephone, password } = JSON.parse(body);
        
        if (!telephone || !password) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Téléphone et mot de passe requis" }));
          return;
        }
        
        const client = await pool.connect();
        const result = await client.query(`
          SELECT id, nom, prenom, telephone, email, role 
          FROM "Users" 
          WHERE telephone = $1 AND password = $2
        `, [telephone, password]);
        client.release();
        
        if (result.rows.length > 0) {
          const user = result.rows[0];
          const token = Buffer.from(JSON.stringify({ id: user.id, telephone: user.telephone })).toString('base64');
          
          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            message: "Connexion réussie",
            token: token,
            user: user
          }));
        } else {
          res.writeHead(401, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Identifiants incorrects" }));
        }
      } catch (error) {
        res.writeHead(500, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ message: "Erreur lors de la connexion", error: error.message }));
      }
    });
    return;
  }

  // Route non trouvée
  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ message: "Route non trouvée" }));
});

// Démarrer le serveur avec test de base de données
testDatabaseConnection().then(() => {
  server.listen(port, () => {
    console.log(`🚀 Server GO'UP démarré sur le port ${port}`);
    console.log(`🌐 URL: https://votre-app.onrender.com`);
    console.log(`📊 Health: https://votre-app.onrender.com/health`);
    console.log(`🏆 Groupes: https://votre-app.onrender.com/api/groupes/public`);
    console.log(`🔐 Login: POST https://votre-app.onrender.com/api/auth/login`);
    console.log(`🔍 Vérifier code: POST https://votre-app.onrender.com/api/groupes/verify-code`);
    console.log(`👥 Rejoindre: POST https://votre-app.onrender.com/api/groupes/join`);
    console.log(``);
    console.log('✅ Base de données Neon connectée');
    console.log('✅ Variables d\'environnement chargées');
  });
}).catch(err => {
  console.error('❌ Erreur de démarrage:', err);
  process.exit(1);
});
