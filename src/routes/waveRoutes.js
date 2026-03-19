const express = require('express');
const router = express.Router();
const waveController = require('../controllers/waveController');
const auth = require('../middleware/auth');

// Routes protégées
router.post('/paiement/initier', auth, waveController.initierPaiement);
router.get('/contributions/:groupeId', auth, waveController.getMesContributions);
router.get('/statut/:contributionId', auth, waveController.verifierStatut);

// Webhook Wave (pas d'authentification requise)
router.post('/webhook', waveController.webhook);

module.exports = router;
