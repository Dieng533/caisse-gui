const { User } = require("../models");
const multer = require("multer");
const path = require("path");

// Configuration de multer pour l'upload des photos
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, "uploads/profiles/");
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + "-" + Math.round(Math.random() * 1E9);
    cb(null, "profile-" + req.user.id + "-" + uniqueSuffix + path.extname(file.originalname));
  },
});

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB max
  },
  fileFilter: (req, file, cb) => {
    const allowedTypes = /jpeg|jpg|png|gif/;
    const extname = allowedTypes.test(path.extname(file.originalname).toLowerCase());
    const mimetype = allowedTypes.test(file.mimetype);

    if (mimetype && extname) {
      return cb(null, true);
    } else {
      cb(new Error("Seuls les fichiers JPEG, JPG, PNG et GIF sont autorisés"));
    }
  },
});

// Mettre à jour la photo de profil
exports.updateProfilePicture = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ message: "Aucune photo fournie" });
    }

    const user = await User.findByPk(req.user.id);
    if (!user) {
      return res.status(404).json({ message: "Utilisateur non trouvé" });
    }

    // Mettre à jour l'URL de la photo de profil
    await user.update({
      photoProfile: `/uploads/profiles/${req.file.filename}`
    });

    res.json({
      message: "Photo de profil mise à jour avec succès",
      photoProfile: `/uploads/profiles/${req.file.filename}`
    });

  } catch (error) {
    console.error("Erreur mise à jour photo profil:", error);
    res.status(500).json({ message: error.message });
  }
};

// Middleware pour l'upload de photo
exports.uploadProfilePicture = upload.single("photoProfile");

// Obtenir le profil utilisateur
exports.getProfile = async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: ['id', 'nom', 'prenom', 'telephone', 'email', 'role', 'photoProfile', 'createdAt']
    });

    if (!user) {
      return res.status(404).json({ message: "Utilisateur non trouvé" });
    }

    res.json(user);

  } catch (error) {
    console.error("Erreur récupération profil:", error);
    res.status(500).json({ message: error.message });
  }
};
