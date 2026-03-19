const swaggerJsdoc = require('swagger-jsdoc');
const swaggerUi = require('swagger-ui-express');

// Configuration de Swagger
const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'API GO\'UP - Tontine en Ligne',
      version: '1.0.0',
      description: 'Documentation de l\'API pour l\'application de tontine GO\'UP',
      contact: {
        name: 'Support GO\'UP',
        email: 'support@goup.com'
      }
    },
    servers: [
      {
        url: 'http://localhost:5000/api',
        description: 'Serveur de développement'
      }
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'Authentification JWT'
        }
      }
    },
    security: [
      {
        bearerAuth: []
      }
    ]
  },
  apis: ['./src/routes/*.js', './src/controllers/*.js'], // Fichiers à scanner
};

const specs = swaggerJsdoc(options);

module.exports = {
  specs,
  swaggerUi,
  swaggerUiOptions: {
    explorer: true,
    customCss: '.swagger-ui .topbar { display: none }',
    customSiteTitle: 'GO\'UP API Documentation'
  }
};
