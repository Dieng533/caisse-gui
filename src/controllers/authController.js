const bcrypt = require("bcrypt");
const { User } = require("../models");
const generateToken = require("../utils/generateToken");

exports.register = async (req, res) => {
  try {
    const { nom, prenom, telephone, password } = req.body;
    
    console.log("Données reçues:", { nom, prenom, telephone, password: password ? "***" : "undefined" });

    if (!nom || !prenom || !telephone || !password) {
      return res.status(400).json({ message: "Tous les champs sont obligatoires" });
    }

    const existingUser = await User.findOne({ where: { telephone } });
    if (existingUser) {
      return res.status(400).json({ message: "Téléphone déjà utilisé" });
    }

    const hashedPassword = await bcrypt.hash(password, 12);

    const user = await User.create({
      nom,
      prenom,
      telephone,
      password: hashedPassword
    });

    const token = generateToken(user);

    res.status(201).json({
      user: {
        id: user.id,
        nom: user.nom,
        prenom: user.prenom,
        telephone: user.telephone
      },
      token
    });

  } catch (error) {
    console.error("Register Error:", error);
    res.status(500).json({ message: "Erreur serveur", error: error.message });
  }
};

exports.login = async (req, res) => {
  try {
    const { telephone, password } = req.body;

    if (!telephone || !password) {
      return res.status(400).json({ message: "Téléphone et mot de passe requis" });
    }

    const user = await User.findOne({ where: { telephone } });
    if (!user) {
      return res.status(404).json({ message: "Utilisateur introuvable" });
    }

    const valid = await bcrypt.compare(password, user.password);
    if (!valid) {
      return res.status(401).json({ message: "Mot de passe incorrect" });
    }

    const token = generateToken(user);

    res.json({
      user: {
        id: user.id,
        nom: user.nom,
        prenom: user.prenom,
        telephone: user.telephone
      },
      token
    });

  } catch (error) {
    console.error("Login Error:", error);
    res.status(500).json({ message: "Erreur serveur", error: error.message });
  }
};


// ===============================
// PROFIL UTILISATEUR CONNECTÉ
// ===============================

exports.getMe = async (req, res) => {
  try {

    const user = await User.findByPk(req.user.id, {
      attributes: ["id", "nom", "prenom", "telephone"]
    });

    if (!user) {
      return res.status(404).json({ message: "Utilisateur introuvable" });
    }

    res.json(user);

  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};