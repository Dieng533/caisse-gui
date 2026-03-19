const express = require('express');
const router = express.Router();
const mesGroupesController = require('../controllers/mesGroupesController');
const auth = require('../middleware/auth');

// Route protégée
router.get('/mes-groupes', auth, mesGroupesController.getMesGroupes);

module.exports = router;
