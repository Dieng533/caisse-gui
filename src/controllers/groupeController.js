const { Groupe, User, Membre, Contribution } = require("../models");

// Générer un code d'invitation unique
function generateInviteCode() {
  const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let code = '';
  for (let i = 0; i < 8; i++) {
    code += characters.charAt(Math.floor(Math.random() * characters.length));
  }
  return code;
}

/**
 * @swagger
 * /groupes/create:
 *   post:
 *     summary: Créer un nouveau groupe
 *     tags: [Groupes]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               nom:
 *                 type: string
 *                 description: Nom du groupe
 *                 example: "Tontine Solidarité"
 *               montantCotisation:
 *                 type: integer
 *                 description: Montant de la cotisation en FCFA
 *                 example: 10000
 *               nombreMembres:
 *                 type: integer
 *                 description: Nombre de membres total
 *                 example: 6
 *               frequence:
 *                 type: string
 *                 enum: [journalier, hebdomadaire, mensuel, trimestriel, annuel]
 *                 description: Fréquence des cotisations
 *                 example: "mensuel"
 *     responses:
 *       201:
 *         description: Groupe créé avec succès
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:
 *                   type: string
 *                   example: "Groupe créé avec succès"
 *                 groupe:
 *                   type: object
 *                   properties:
 *                     id:
 *                       type: string
 *                       format: uuid
 *                     nom:
 *                       type: string
 *                     inviteCode:
 *                       type: string
 *                       description: Code d'invitation à partager
 *       400:
 *         description: Erreur de validation
 *       401:
 *         description: Non authentifié
 */
exports.createGroupe = async (req, res) => {
  try {
    const inviteCode = generateInviteCode();
    
    const groupe = await Groupe.create({
      nom: req.body.nom,
      montantCotisation: req.body.montantCotisation,
      nombreMembres: req.body.nombreMembres,
      frequence: req.body.frequence,
      inviteCode: inviteCode,
      UserId: req.user.id
    });

    // Ajouter l'admin comme membre automatiquement
    await Membre.create({
      nom: req.user.nom,
      telephone: req.user.telephone,
      UserId: req.user.id,
      GroupeId: groupe.id
    });

    res.status(201).json({
      message: "Groupe créé avec succès",
      groupe: {
        id: groupe.id,
        nom: groupe.nom,
        montantCotisation: groupe.montantCotisation,
        frequence: groupe.frequence,
        inviteCode: groupe.inviteCode
      }
    });
  } catch (error) {
    console.error("Erreur création groupe:", error);
    res.status(500).json({ message: error.message });
  }
};

// Récupérer les groupes d'un admin
exports.getGroupes = async (req, res) => {
  const groupes = await Groupe.findAll({
    where: { UserId: req.user.id }
  });

  res.json(groupes);
};

exports.searchGroupes = async (req, res) => {
  try {
    const { nom } = req.query;

    const groupes = await Groupe.findAll({
      where: {
        nom: {
          [require("sequelize").Op.like]: `%${nom}%`
        }
      },
      attributes: ["id", "nom", "montantCotisation", "frequence", "inviteCode"]
    });

    res.json(groupes);

  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

/**
 * @swagger
 * /groupes/public:
 *   get:
 *     summary: Récupérer tous les groupes publics
 *     tags: [Groupes]
 *     responses:
 *       200:
 *         description: Liste des groupes publics
 *         content:
 *           application/json:
 *             schema:
 *               type: array
 *               items:
 *                 type: object
 *                 properties:
 *                   id:
 *                     type: string
 *                     format: uuid
 *                   nom:
 *                     type: string
 *                   montantCotisation:
 *                     type: integer
 *                   frequence:
 *                     type: string
 *                   createdAt:
 *                     type: string
 *                     format: date-time
 */
exports.getAllPublicGroupes = async (req, res) => {
  try {
    const groupes = await Groupe.findAll({
      attributes: ["id", "nom", "montantCotisation", "frequence", "createdAt"]
    });

    res.json(groupes);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Rechercher des groupes publiquement (sans authentification)
exports.searchPublicGroupes = async (req, res) => {
  try {
    const { nom } = req.query;

    if (!nom) {
      return res.status(400).json({ message: "Le paramètre 'nom' est requis" });
    }

    const groupes = await Groupe.findAll({
      where: {
        nom: {
          [require("sequelize").Op.like]: `%${nom}%`
        }
      },
      attributes: ["id", "nom", "montantCotisation", "frequence", "createdAt"]
    });

    res.json(groupes);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

/**
 * @swagger
 * /groupes/join:
 *   post:
 *     summary: Rejoindre un groupe avec code d'invitation
 *     tags: [Groupes]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               inviteCode:
 *                 type: string
 *                 description: Code d'invitation du groupe
 *                 example: "ABC12345"
 *               telephone:
 *                 type: string
 *                 description: Numéro de téléphone de l'utilisateur
 *                 example: "775335720"
 *     responses:
 *       200:
 *         description: Adhésion réussie
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:
 *                   type: string
 *                   example: "Vous avez rejoint le groupe avec succès"
 *                 membre:
 *                   type: object
 *       400:
 *         description: Erreur de validation ou déjà membre
 *       404:
 *         description: Code invalide ou utilisateur non trouvé
 */
exports.rejoindreGroupe = async (req, res) => {
  try {
    const { inviteCode, telephone } = req.body;
    
    console.log("Rejoindre groupe - Données reçues:", { inviteCode, telephone });

    if (!inviteCode || !telephone) {
      return res.status(400).json({ message: "Le code d'invitation et le téléphone sont requis" });
    }

    const groupe = await Groupe.findOne({
      where: { inviteCode: inviteCode }
    });

    if (!groupe) {
      return res.status(404).json({ message: "Code d'invitation invalide" });
    }

    // Vérifier si l'utilisateur existe par téléphone
    const user = await User.findOne({
      where: { telephone: telephone.trim() }
    });

    if (!user) {
      return res.status(404).json({ 
        message: "Aucun compte trouvé pour ce numéro de téléphone",
        needsAccount: true 
      });
    }

    // Vérifier si déjà membre
    const existing = await Membre.findOne({
      where: {
        UserId: user.id,
        GroupeId: groupe.id
      }
    });

    if (existing) {
      return res.status(400).json({
        message: "Vous êtes déjà membre du groupe"
      });
    }

    const membre = await Membre.create({
      nom: user.nom,
      telephone: user.telephone,
      UserId: user.id,
      GroupeId: groupe.id
    });

    res.json({
      message: "Vous avez rejoint le groupe avec succès",
      membre
    });

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Récupérer mes groupes
exports.getMesGroupes = async (req, res) => {
  try {
    // Utiliser une requête SQL directe pour éviter les problèmes d'associations
    const groupes = await require("../config/database").query(`
      SELECT DISTINCT g.* 
      FROM "Groupes" g
      INNER JOIN "Membres" m ON g."id" = m."GroupeId" 
      WHERE m."UserId" = :userId
      ORDER BY g."createdAt" DESC
    `, {
      replacements: { userId: req.user.id },
      type: require("sequelize").QueryTypes.SELECT
    });

    res.json(groupes);

  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

/**
 * @swagger
 * /groupes/check-user:
 *   post:
 *     summary: Vérifier si un utilisateur existe par téléphone
 *     tags: [Groupes]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               telephone:
 *                 type: string
 *                 description: Numéro de téléphone à vérifier
 *                 example: "775335720"
 *     responses:
 *       200:
 *         description: Résultat de la vérification
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 exists:
 *                   type: boolean
 *                   description: L'utilisateur existe ou non
 *                 user:
 *                   type: object
 *                   properties:
 *                     id:
 *                       type: string
 *                       format: uuid
 *                     nom:
 *                       type: string
 *                     prenom:
 *                       type: string
 *                     telephone:
 *                       type: string
 *       400:
 *         description: Numéro de téléphone manquant
 */
// Vérifier si un utilisateur existe par téléphone
exports.checkUserByPhone = async (req, res) => {
  try {
    const { telephone } = req.body;

    if (!telephone) {
      return res.status(400).json({ message: "Le numéro de téléphone est requis" });
    }

    const user = await User.findOne({
      where: { telephone: telephone.trim() }
    });

    if (user) {
      res.json({
        exists: true,
        user: {
          id: user.id,
          nom: user.nom,
          prenom: user.prenom,
          telephone: user.telephone
        }
      });
    } else {
      res.json({
        exists: false,
        message: "Utilisateur non trouvé"
      });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Obtenir les détails d'un groupe avec membres et paiements
exports.getGroupeDetails = async (req, res) => {
  try {
    const { groupeId } = req.params;

    const groupe = await Groupe.findOne({
      where: { id: groupeId }
    });

    if (!groupe) {
      return res.status(404).json({ message: "Groupe non trouvé" });
    }

    // Récupérer les membres séparément
    const membres = await require("../config/database").query(`
      SELECT m.*, u.nom, u.prenom, u.telephone 
      FROM "Membres" m
      LEFT JOIN "Users" u ON m."UserId" = u."id"
      WHERE m."GroupeId" = :groupeId
      ORDER BY m."createdAt" ASC
    `, {
      replacements: { groupeId },
      type: require("sequelize").QueryTypes.SELECT
    });

    res.json({
      ...groupe.toJSON(),
      membres: membres
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Obtenir les paiements d'un groupe
exports.getGroupePayments = async (req, res) => {
  try {
    const { groupeId } = req.params;

    // Récupérer tous les membres du groupe
    const membres = await require("../config/database").query(`
      SELECT m.*, u.nom, u.prenom, u.telephone 
      FROM "Membres" m
      LEFT JOIN "Users" u ON m."UserId" = u."id"
      WHERE m."GroupeId" = :groupeId
      ORDER BY m."createdAt" ASC
    `, {
      replacements: { groupeId },
      type: require("sequelize").QueryTypes.SELECT
    });

    // Pour chaque membre, récupérer ses paiements
    const membresAvecPaiements = await Promise.all(
      membres.map(async (membre) => {
        const paiements = await require("../config/database").query(`
          SELECT * FROM "Contributions" 
          WHERE "MembreId" = :membreId AND "GroupeId" = :groupeId
          ORDER BY "createdAt" DESC
        `, {
          replacements: { 
            membreId: membre.id,
            groupeId 
          },
          type: require("sequelize").QueryTypes.SELECT
        });

        return {
          ...membre,
          paiements: paiements,
          dernierPaiement: paiements.length > 0 ? paiements[0].createdAt : null,
          totalPaye: paiements.reduce((sum, p) => sum + parseFloat(p.montant || 0), 0),
          nombrePaiements: paiements.length
        };
      })
    );

    res.json(membresAvecPaiements);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};