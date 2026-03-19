const http = require('http');

const port = 5000;

const server = http.createServer((req, res) => {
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
      status: "Local Development",
      endpoints: {
        auth: "/api/auth",
        groupes: "/api/groupes",
        profile: "/api/profile",
        health: "/health"
      }
    }));
    return;
  }

  // Health check
  if (url === '/health' && method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      status: 'OK',
      timestamp: new Date().toISOString(),
      environment: 'development'
    }));
    return;
  }

  // Groupes publics
  if (url === '/api/groupes/public' && method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify([
      {
        id: "1",
        nom: "Tontine Solidarité",
        montantCotisation: 10000,
        frequence: "mensuel",
        createdAt: new Date().toISOString()
      },
      {
        id: "2", 
        nom: "Epargne Familiale",
        montantCotisation: 5000,
        frequence: "hebdomadaire",
        createdAt: new Date().toISOString()
      }
    ]));
    return;
  }

  // Vérifier code d'invitation
  if (url === '/api/groupes/verify-code' && method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', () => {
      try {
        const { inviteCode } = JSON.parse(body);
        
        if (!inviteCode) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Code d'invitation requis" }));
          return;
        }
        
        // Simulation de vérification
        if (inviteCode === "ABC12345") {
          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            valid: true,
            groupe: {
              id: "1",
              nom: "Tontine Solidarité",
              montantCotisation: 10000,
              frequence: "mensuel"
            }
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
        res.end(JSON.stringify({ message: "JSON invalide" }));
      }
    });
    return;
  }

  // Rejoindre un groupe
  if (url === '/api/groupes/join' && method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', () => {
      try {
        const { inviteCode, telephone } = JSON.parse(body);
        
        if (!inviteCode || !telephone) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Code d'invitation et téléphone requis" }));
          return;
        }
        
        // Simulation de vérification
        if (inviteCode === "ABC12345") {
          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            message: "Vous avez rejoint le groupe avec succès",
            groupe: {
              id: "1",
              nom: "Tontine Solidarité",
              montantCotisation: 10000,
              frequence: "mensuel"
            }
          }));
        } else {
          res.writeHead(404, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Code d'invitation invalide" }));
        }
      } catch (error) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ message: "JSON invalide" }));
      }
    });
    return;
  }

  // Login
  if (url === '/api/auth/login' && method === 'POST') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', () => {
      try {
        const { telephone, password } = JSON.parse(body);
        
        if (!telephone || !password) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Téléphone et mot de passe requis" }));
          return;
        }
        
        // Simulation de connexion
        if (telephone === "775335720" && password === "1234") {
          res.writeHead(200, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({
            message: "Connexion réussie",
            token: "mock_jwt_token_12345",
            user: {
              id: "1",
              nom: "Dieng",
              prenom: "Aly",
              telephone: "775335720",
              role: "user"
            }
          }));
        } else {
          res.writeHead(401, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ message: "Identifiants incorrects" }));
        }
      } catch (error) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ message: "JSON invalide" }));
      }
    });
    return;
  }

  // Route non trouvée
  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ message: "Route non trouvée" }));
});

server.listen(port, () => {
  console.log(`🚀 Server GO'UP démarré sur le port ${port}`);
  console.log(`🌐 URL: http://localhost:${port}`);
  console.log(`📊 Health: http://localhost:${port}/health`);
  console.log(`🏆 Groupes: http://localhost:${port}/api/groupes/public`);
  console.log(`🔐 Login: POST http://localhost:${port}/api/auth/login`);
  console.log(`� Vérifier code: POST http://localhost:${port}/api/groupes/verify-code`);
  console.log(`�👥 Rejoindre: POST http://localhost:${port}/api/groupes/join`);
  console.log('');
  console.log('📋 Test credentials:');
  console.log('   Téléphone: 775335720');
  console.log('   Mot de passe: 1234');
  console.log('   Code invitation: ABC12345');
});
