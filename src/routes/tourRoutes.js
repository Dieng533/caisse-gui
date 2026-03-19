const express = require("express");
const router = express.Router();
const tourController = require("../controllers/tourController");
const authMiddleware = require("../middlewares/authMiddleware");

// Générer automatiquement les tours pour un groupe
router.post("/generate/:groupeId", authMiddleware, tourController.generateTours);

// Voir tous les tours d’un groupe
router.get("/:groupeId", authMiddleware, tourController.getTours);

module.exports = router;