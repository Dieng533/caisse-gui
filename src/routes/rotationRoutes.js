const express = require('express');
const router = express.Router();
const rotationController = require('../controllers/rotationController');
const auth = require('../middleware/auth');

// Routes protégées
router.post('/groupes/:groupeId/rotations', auth, rotationController.creerRotation);
router.post('/rotations/:rotationId/transfert', auth, rotationController.executerTransfert);
router.get('/groupes/:groupeId/rotation/verifier', auth, rotationController.verifierRotation);
router.get('/groupes/:groupeId/rotations', auth, rotationController.getRotationsGroupe);

// Route système pour vérification automatique
router.post('/rotations/verifier-automatique', rotationController.verifierRotationsAutomatiques);

module.exports = router;
