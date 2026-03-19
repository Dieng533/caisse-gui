const express = require("express");
const router = express.Router();
const auth = require("../middleware/auth");
const profileController = require("../controllers/profileController");

// Middleware pour servir les fichiers uploadés
router.use('/uploads/profiles', express.static('uploads/profiles'));

// Routes protégées
router.get("/profile", auth, profileController.getProfile);
router.post("/profile/picture", auth, profileController.uploadProfilePicture, profileController.updateProfilePicture);

module.exports = router;
