// 🧪 Script pour tester localement la configuration Render
// Exécuter avec: node test_local_render.js

const http = require('http');

// Configuration locale (simule Render)
const port = 5000;
const dbUrl = process.env.DB_URL || 'postgresql://neondb_owner:npg_G6qirPJnWdC9@ep-odd-violet-alakf85i-pooler.c-3.eu-central-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require';
const jwtSecret = process.env.JWT_SECRET || 'goup_secret_key';

console.log('🧪 Test de la configuration Render en local...');
console.log('==========================================');
console.log(`📊 DB_URL: ${dbUrl.substring(0, 50)}...`);
console.log(`🔑 JWT_SECRET: ${jwtSecret.substring(0, 10)}...`);
console.log('');

// Test des endpoints
const tests = [
  {
    name: 'Health Check',
    method: 'GET',
    path: '/health',
    expected: 200
  },
  {
    name: 'Groupes Publics',
    method: 'GET',
    path: '/api/groupes/public',
    expected: 200
  },
  {
    name: 'Vérifier Code Valide',
    method: 'POST',
    path: '/api/groupes/verify-code',
    body: { inviteCode: 'ABC12345' },
    expected: 200
  },
  {
    name: 'Vérifier Code Invalide',
    method: 'POST',
    path: '/api/groupes/verify-code',
    body: { inviteCode: 'WRONG123' },
    expected: 200
  },
  {
    name: 'Login Admin',
    method: 'POST',
    path: '/api/auth/login',
    body: { telephone: '7700000000', password: 'admin123' },
    expected: 200
  },
  {
    name: 'Login User',
    method: 'POST',
    path: '/api/auth/login',
    body: { telephone: '775335720', password: '1234' },
    expected: 200
  },
  {
    name: 'Rejoindre Groupe',
    method: 'POST',
    path: '/api/groupes/join',
    body: { inviteCode: 'ABC12345', telephone: '775335720' },
    expected: 200
  }
];

async function runTests() {
  console.log('🚀 Démarrage des tests...');
  console.log('');
  
  let passed = 0;
  let failed = 0;
  
  for (const test of tests) {
    try {
      const result = await makeRequest(test);
      
      if (result.status === test.expected) {
        console.log(`✅ ${test.name}: ${result.status}`);
        if (result.data) {
          console.log(`   📄 ${JSON.stringify(result.data).substring(0, 100)}...`);
        }
        passed++;
      } else {
        console.log(`❌ ${test.name}: ${result.status} (attendu: ${test.expected})`);
        console.log(`   📄 ${result.data}`);
        failed++;
      }
    } catch (error) {
      console.log(`💥 ${test.name}: Erreur - ${error.message}`);
      failed++;
    }
    console.log('');
  }
  
  console.log('📊 Résultats:');
  console.log(`✅ Réussis: ${passed}`);
  console.log(`❌ Échoués: ${failed}`);
  console.log(`📈 Total: ${passed + failed}`);
  
  if (failed === 0) {
    console.log('');
    console.log('🎉 Tous les tests passés ! Votre application est prête pour Render.');
  } else {
    console.log('');
    console.log('⚠️ Certains tests ont échoué. Vérifiez la configuration avant le déploiement.');
  }
}

function makeRequest(test) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 'localhost',
      port: port,
      path: test.path,
      method: test.method,
      headers: {
        'Content-Type': 'application/json'
      }
    };
    
    const req = http.request(options, (res) => {
      let data = '';
      
      res.on('data', (chunk) => {
        data += chunk;
      });
      
      res.on('end', () => {
        try {
          const jsonData = data ? JSON.parse(data) : null;
          resolve({ status: res.statusCode, data: jsonData });
        } catch (e) {
          resolve({ status: res.statusCode, data: data });
        }
      });
    });
    
    req.on('error', (err) => {
      reject(err);
    });
    
    if (test.body) {
      req.write(JSON.stringify(test.body));
    }
    
    req.end();
  });
}

// Vérifier si le serveur est démarré
function checkServer() {
  return new Promise((resolve, reject) => {
    http.get(`http://localhost:${port}/health`, (res) => {
      if (res.statusCode === 200) {
        resolve();
      } else {
        reject(new Error(`Server returned ${res.statusCode}`));
      }
    }).on('error', (err) => {
      reject(err);
    });
  });
}

// Démarrer les tests
console.log('🔍 Vérification que le serveur est démarré...');
checkServer()
  .then(() => {
    console.log('✅ Serveur trouvé, lancement des tests...\n');
    runTests();
  })
  .catch(() => {
    console.log('❌ Serveur non trouvé. Démarrez-le avec:');
    console.log('   cd goup-backend');
    console.log('   npm start');
    console.log('');
    console.log('Ou en local:');
    console.log('   node src/simple-server.js');
    process.exit(1);
  });
