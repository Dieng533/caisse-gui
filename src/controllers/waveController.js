const waveService = require('../services/waveService');
const { Groupe, Membre, Contribution } = require('../models');

// Initier un paiement Wave
exports.initierPaiement = async (req, res) => {
  try {
    const { groupeId, montant } = req.body;
    const userId = req.user.id;

    // Vérifier que l'utilisateur est membre du groupe
    const membre = await Membre.findOne({
      where: {
        UserId: userId,
        GroupeId: groupeId
      }
    });

    if (!membre) {
      return res.status(403).json({ message: "Vous n'êtes pas membre de ce groupe" });
    }

    // Récupérer le groupe pour obtenir le cycle actuel
    const groupe = await Groupe.findByPk(groupeId);
    const cycleActuel = groupe.cycleActuel || 1;

    // Vérifier si le membre a déjà payé pour ce cycle
    const contributionExistante = await Contribution.findOne({
      where: {
        MembreId: membre.id,
        GroupeId: groupeId,
        cycleNumber: cycleActuel
      }
    });

    if (contributionExistante && contributionExistante.statut === 'success') {
      return res.status(400).json({ message: "Vous avez déjà payé votre contribution pour ce cycle" });
    }

    // Créer la contribution
    const result = await waveService.creerContributionEtPayer(
      groupeId,
      membre.id,
      montant,
      cycleActuel
    );

    // Initier le paiement Wave
    const paiementWave = await waveService.initierPaiement(
      montant,
      req.user.telephone,
      `Contribution ${groupe.nom} - Cycle ${cycleActuel}`
    );

    res.json({
      message: "Paiement initié avec succès",
      contribution: result.contribution,
      paiement: paiementWave
    });

  } catch (error) {
    console.error("Erreur initiation paiement:", error);
    res.status(500).json({ message: error.message });
  }
};

// Webhook Wave
exports.webhook = async (req, res) => {
  try {
    const signature = req.headers['x-wave-signature'];
    const payload = req.body;

    await waveService.traiterWebhook(payload, signature);

    res.json({ success: true });

  } catch (error) {
    console.error("Erreur webhook Wave:", error);
    res.status(400).json({ message: error.message });
  }
};

// Vérifier le statut d'un paiement
exports.verifierStatut = async (req, res) => {
  try {
    const { contributionId } = req.params;
    const userId = req.user.id;

    const contribution = await Contribution.findOne({
      where: {
        id: contributionId
      },
      include: [
        {
          model: Membre,
          as: 'membre',
          where: { UserId: userId }
        }
      ]
    });

    if (!contribution) {
      return res.status(404).json({ message: "Contribution non trouvée" });
    }

    if (!contribution.referenceWave) {
      return res.status(400).json({ message: "Aucun paiement Wave associé" });
    }

    const statut = await waveService.verifierStatutPaiement(contribution.referenceWave);

    res.json({
      contribution: contribution,
      statutPaiement: statut
    });

  } catch (error) {
    console.error("Erreur vérification statut:", error);
    res.status(500).json({ message: error.message });
  }
};

// Obtenir l'historique des contributions d'un membre
exports.getMesContributions = async (req, res) => {
  try {
    const userId = req.user.id;
    const { groupeId } = req.params;

    const membre = await Membre.findOne({
      where: {
        UserId: userId,
        GroupeId: groupeId
      }
    });

    if (!membre) {
      return res.status(403).json({ message: "Vous n'êtes pas membre de ce groupe" });
    }

    const contributions = await Contribution.findAll({
      where: {
        MembreId: membre.id,
        GroupeId: groupeId
      },
      order: [['cycleNumber', 'DESC'], ['createdAt', 'DESC']]
    });

    res.json(contributions);

  } catch (error) {
    console.error("Erreur récupération contributions:", error);
    res.status(500).json({ message: error.message });
  }
};
