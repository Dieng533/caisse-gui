const jwt = require('jsonwebtoken');
const sequelize = require('../config/database');

// Middleware d'authentification
const auth = async (req, res, next) => {
  try {
    const token = req.header('Authorization')?.replace('Bearer ', '');

    if (!token) {
      return res.status(401).json({ message: 'Accès non autorisé - Token manquant' });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Récupérer l'utilisateur directement avec une requête SQL simple
    const [user] = await sequelize.query(
      'SELECT id, nom, prenom, telephone, role FROM "Users" WHERE id = :id',
      {
        replacements: { id: decoded.id },
        type: sequelize.QueryTypes.SELECT
      }
    );

    if (!user || user.length === 0) {
      return res.status(401).json({ message: 'Accès non autorisé - Utilisateur non trouvé' });
    }

    req.user = user[0];
    next();
  } catch (error) {
    console.error('Erreur auth middleware:', error);
    res.status(401).json({ message: 'Accès non autorisé - Token invalide' });
  }
};

module.exports = auth;
