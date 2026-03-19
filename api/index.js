const express = require("express");
const cors = require("cors");
const helmet = require("helmet");

// Importer les routes
const authRoutes = require("../src/routes/authRoutes");
const groupeRoutes = require("../src/routes/groupeRoutes");
const profileRoutes = require("../src/routes/profileRoutes");

// Importer Swagger
const { specs, swaggerUi, swaggerUiOptions } = require("../swagger");

const app = express();

// Middleware
app.use(cors());
app.use(helmet());
app.use(express.json());

// Routes API
app.use("/api/auth", authRoutes);
app.use("/api/groupes", groupeRoutes);
app.use("/api", profileRoutes);

// Documentation Swagger
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(specs, swaggerUiOptions));

// Route racine
app.get('/', (req, res) => {
  res.json({
    message: "API GO'UP - Tontine en Ligne",
    version: "1.0.0",
    documentation: "/api-docs",
    endpoints: {
      auth: "/api/auth",
      groupes: "/api/groupes",
      profile: "/api/profile"
    }
  });
});

// Health check
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Export pour Vercel
module.exports = app;
