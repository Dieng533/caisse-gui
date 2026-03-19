const { Tour, Membre, Groupe } = require("../models");

// Génération automatique des tours
exports.generateTours = async (req, res) => {
  try {
    const { groupeId } = req.params;

    // Vérifier le groupe
    const groupe = await Groupe.findByPk(groupeId);
    if (!groupe) return res.status(404).json({ message: "Groupe introuvable" });

    const membres = groupe.Membres;

    if (!membres || membres.length === 0)
      return res.status(400).json({ message: "Aucun membre dans le groupe" });

    // Supprimer anciens tours si existent
    await Tour.destroy({ where: { GroupeId: groupeId } });

    // Créer les tours
    const tours = await Promise.all(
      membres.map((membre, index) =>
        Tour.create({
          GroupeId: groupeId,
          MembreId: membre.id,
          ordre: index + 1,
          statut: "en_attente"
        })
      )
    );

    res.json({ message: "Tours générés automatiquement", tours });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Voir tous les tours d’un groupe
exports.getTours = async (req, res) => {
  try {
    const { groupeId } = req.params;
    const tours = await Tour.findAll({
      where: { GroupeId: groupeId }
    });
    res.json(tours);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};