const sequelize = require("../config/database");

// Obtenir les groupes d'un utilisateur connecté
exports.getMesGroupes = async (req, res) => {
  try {
    const userId = req.user.id;

    // Récupérer les groupes où l'utilisateur est membre avec une requête SQL simple
    const groupes = await sequelize.query(`
      SELECT DISTINCT g.* 
      FROM "Groupes" g
      INNER JOIN "Membres" m ON g."id" = m."GroupeId" 
      WHERE m."UserId" = :userId
      ORDER BY g."createdAt" DESC
    `, {
      replacements: { userId },
      type: sequelize.QueryTypes.SELECT
    });

    res.json(groupes);

  } catch (error) {
    console.error("Erreur getMesGroupes:", error);
    res.status(500).json({ message: error.message });
  }
};
