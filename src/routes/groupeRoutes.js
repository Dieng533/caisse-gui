const express = require("express");
const router = express.Router();

const groupeController = require("../controllers/groupeController");
const authMiddleware = require("../middlewares/authMiddleware");

router.post("/", authMiddleware, groupeController.createGroupe);

router.get("/", authMiddleware, groupeController.getGroupes);

// Routes spécifiques d'abord pour éviter les conflits
router.get("/mes-groupes", authMiddleware, groupeController.getMesGroupes);
router.get("/public", groupeController.getAllPublicGroupes);
router.get("/search", groupeController.searchPublicGroupes);

// Vérifier si un utilisateur existe par téléphone (publique)
router.post("/check-user", groupeController.checkUserByPhone);

// Routes paramétriques après les routes spécifiques
router.get("/:groupeId", authMiddleware, groupeController.getGroupeDetails);
router.get("/:groupeId/paiements", authMiddleware, groupeController.getGroupePayments);

router.post("/rejoindre", groupeController.rejoindreGroupe);

module.exports = router;