// require("dotenv").config()

const express = require("express")
const cors = require("cors")
// const helmet = require("helmet")

const app = express()

// Middleware
app.use(express.json())
app.use(cors())
// app.use(helmet())

// Routes de base pour tester
app.get('/', (req, res) => {
  res.json({
    message: "API GO'UP - Tontine en Ligne",
    version: "1.0.0",
    status: "Local Development",
    endpoints: {
      auth: "/api/auth",
      groupes: "/api/groupes",
      profile: "/api/profile",
      health: "/health"
    }
  })
})

app.get('/health', (req, res) => {
  res.status(200).json({ 
    status: 'OK', 
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development'
  })
})

// Routes API (simplifiées pour le test)
app.get('/api/groupes/public', (req, res) => {
  res.json([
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
  ])
})

app.post('/api/groupes/join', (req, res) => {
  const { inviteCode, telephone } = req.body
  
  if (!inviteCode || !telephone) {
    return res.status(400).json({ message: "Code d'invitation et téléphone requis" })
  }
  
  // Simulation de vérification
  if (inviteCode === "ABC12345") {
    res.json({
      message: "Vous avez rejoint le groupe avec succès",
      groupe: {
        id: "1",
        nom: "Tontine Solidarité",
        montantCotisation: 10000,
        frequence: "mensuel"
      }
    })
  } else {
    res.status(404).json({ message: "Code d'invitation invalide" })
  }
})

app.post('/api/auth/login', (req, res) => {
  const { telephone, password } = req.body
  
  if (!telephone || !password) {
    return res.status(400).json({ message: "Téléphone et mot de passe requis" })
  }
  
  // Simulation de connexion
  if (telephone === "775335720" && password === "1234") {
    res.json({
      message: "Connexion réussie",
      token: "mock_jwt_token_12345",
      user: {
        id: "1",
        nom: "Dieng",
        prenom: "Aly",
        telephone: "775335720",
        role: "user"
      }
    })
  } else {
    res.status(401).json({ message: "Identifiants incorrects" })
  }
})

const PORT = process.env.PORT || 5000

app.listen(PORT, () => {
  console.log(`🚀 Server GO'UP démarré sur le port ${PORT}`)
  console.log(`🌐 URL: http://localhost:${PORT}`)
  console.log(`📊 Health: http://localhost:${PORT}/health`)
  console.log(`📚 Documentation: http://localhost:${PORT}/api-docs`)
})
