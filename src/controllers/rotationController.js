const RotationService = require("../services/rotationService");
const { Groupe, Membre, Contribution } = require("../models");

// Créer une rotation manuelle (pour l'admin)
exports.creerRotation = async (req, res) => {
  try {
    const { groupeId } = req.params;
    const groupe = await Groupe.findByPk(groupeId);

    if (!groupe) {
      return res.status(404).json({ message: "Groupe non trouvé" });
    }

    const cycleActuel = groupe.cycleActuel || 1;
    const result = await RotationService.creerRotation(groupeId, cycleActuel);

    res.json({
      message: "Rotation créée avec succès",
      ...result
    });

  } catch (error) {
    console.error("Erreur création rotation:", error);
    res.status(500).json({ message: error.message });
  }
};

// Exécuter le transfert Wave
exports.executerTransfert = async (req, res) => {
  try {
    const { rotationId } = req.params;
    const rotation = await Rotation.findByPk(rotationId);

    if (!rotation) {
      return res.status(404).json({ message: "Rotation non trouvée" });
    }

    if (rotation.statut !== 'en_cours') {
      return res.status(400).json({ message: "Cette rotation n'est pas en cours" });
    }

    // Récupérer le bénéficiaire avec une requête SQL directe
    const [beneficiaire] = await require("../config/database").query(`
      SELECT * FROM "Membres" WHERE id = :beneficiaireId
    `, {
      replacements: { beneficiaireId: rotation.BeneficiaireId },
      type: require("sequelize").QueryTypes.SELECT
    });

    const result = await RotationService.executerTransfertWave(rotation, beneficiaire[0]);

    res.json({
      message: "Transfert effectué avec succès",
      ...result
    });

  } catch (error) {
    console.error("Erreur transfert:", error);
    res.status(500).json({ message: error.message });
  }
};

// Vérifier si une rotation est possible
exports.verifierRotation = async (req, res) => {
  try {
    const { groupeId } = req.params;
    const groupe = await Groupe.findByPk(groupeId);

    if (!groupe) {
      return res.status(404).json({ message: "Groupe non trouvé" });
    }

    const cycleActuel = groupe.cycleActuel || 1;
    const contributionsCompletees = await RotationService.verifierContributionsCompletees(groupeId, cycleActuel);
    const prochainBeneficiaire = await RotationService.getProchainBeneficiaire(groupeId, cycleActuel);

    res.json({
      groupeId: groupeId,
      cycleActuel: cycleActuel,
      contributionsCompletees: contributionsCompletees,
      rotationPossible: contributionsCompletees,
      prochainBeneficiaire: {
        id: prochainBeneficiaire.id,
        nom: prochainBeneficiaire.nom,
        telephone: prochainBeneficiaire.telephone
      }
    });

  } catch (error) {
    console.error("Erreur vérification rotation:", error);
    res.status(500).json({ message: error.message });
  }
};

// Lancer la vérification automatique des rotations
exports.verifierRotationsAutomatiques = async (req, res) => {
  try {
    await RotationService.verifierRotationsEnAttente();
    res.json({ message: "Vérification automatique terminée" });
  } catch (error) {
    console.error("Erreur vérification automatique:", error);
    res.status(500).json({ message: error.message });
  }
};

// Obtenir l'historique des rotations d'un groupe
exports.getRotationsGroupe = async (req, res) => {
  try {
    const { groupeId } = req.params;
    const rotations = await Rotation.findAll({
      where: { GroupeId: groupeId },
      order: [['cycleNumber', 'DESC']]
    });

    // Récupérer les informations des bénéficiaires avec une requête SQL directe
    const rotationsAvecBeneficiaires = await Promise.all(
      rotations.map(async (rotation) => {
        const [beneficiaire] = await require("../config/database").query(`
          SELECT * FROM "Membres" WHERE id = :beneficiaireId
        `, {
          replacements: { beneficiaireId: rotation.BeneficiaireId },
          type: require("sequelize").QueryTypes.SELECT
        });

        return {
          ...rotation.toJSON(),
          beneficiaire: beneficiaire[0] || null
        };
      })
    );

    res.json(rotationsAvecBeneficiaires);
  } catch (error) {
    console.error("Erreur récupération rotations:", error);
    res.status(500).json({ message: error.message });
  }
};
