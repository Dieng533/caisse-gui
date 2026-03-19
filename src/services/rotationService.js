const { Groupe, Membre, Contribution, Rotation, Commission, Transaction } = require("../models");

class RotationService {
  // Calculer la commission GO'UP selon les règles
  static calculerCommission(montantContribution) {
    if (montantContribution <= 500) {
      return 50; // 50 FCFA pour 500 FCFA ou moins
    } else {
      return 100; // 100 FCFA pour plus de 500 FCFA
    }
  }

  // Vérifier si tous les membres ont payé leur contribution pour un cycle
  static async verifierContributionsCompletees(groupeId, cycleNumber) {
    const groupe = await Groupe.findByPk(groupeId, {
      include: [{ model: Membre, as: 'members' }]
    });

    if (!groupe) {
      throw new Error("Groupe non trouvé");
    }

    const contributions = await Contribution.findAll({
      where: {
        GroupeId: groupeId,
        cycleNumber: cycleNumber,
        statut: 'success'
      }
    });

    return contributions.length === groupe.members.length;
  }

  // Identifier le prochain bénéficiaire selon l'ordre de rotation
  static async getProchainBeneficiaire(groupeId, cycleNumber) {
    const groupe = await Groupe.findByPk(groupeId, {
      include: [{ 
        model: Membre, 
        as: 'members',
        order: [['createdAt', 'ASC']] // Ordre d'arrivée dans le groupe
      }]
    });

    if (!groupe) {
      throw new Error("Groupe non trouvé");
    }

    const membres = groupe.members;
    const indexBeneficiaire = cycleNumber % membres.length;
    
    return membres[indexBeneficiaire];
  }

  // Créer une rotation automatique
  static async creerRotation(groupeId, cycleNumber) {
    try {
      // Vérifier que toutes les contributions sont payées
      const contributionsCompletees = await this.verifierContributionsCompletees(groupeId, cycleNumber);
      if (!contributionsCompletees) {
        throw new Error("Toutes les contributions ne sont pas encore payées");
      }

      // Récupérer le groupe et le bénéficiaire
      const groupe = await Groupe.findByPk(groupeId);
      const beneficiaire = await this.getProchainBeneficiaire(groupeId, cycleNumber);

      // Calculer les montants
      const montantContribution = parseFloat(groupe.montantCotisation);
      const nombreMembres = groupe.nombreMembres;
      const montantTotal = montantContribution * nombreMembres;
      const commission = this.calculerCommission(montantContribution);
      const montantNet = montantTotal - commission;

      // Créer la rotation
      const rotation = await Rotation.create({
        cycleNumber: cycleNumber,
        montantTotal: montantTotal,
        montantCommission: commission,
        montantNet: montantNet,
        dateRotation: new Date(),
        statut: 'en_cours',
        GroupeId: groupeId,
        BeneficiaireId: beneficiaire.id
      });

      // Enregistrer la commission
      await Commission.create({
        cycleNumber: cycleNumber,
        montant: commission,
        GroupeId: groupeId
      });

      // Créer les transactions
      await Transaction.create({
        type: 'transfert',
        montant: montantNet,
        statut: 'pending',
        description: `Transfert cycle ${cycleNumber} à ${beneficiaire.nom}`,
        GroupeId: groupeId,
        MembreId: beneficiaire.id
      });

      await Transaction.create({
        type: 'commission',
        montant: commission,
        statut: 'success',
        description: `Commission GO'UP cycle ${cycleNumber}`,
        GroupeId: groupeId
      });

      // Mettre à jour le statut du groupe
      await groupe.update({
        cycleActuel: cycleNumber,
        dernierBeneficiaire: beneficiaire.id
      });

      return {
        success: true,
        rotation: rotation,
        beneficiaire: beneficiaire,
        montantNet: montantNet,
        commission: commission
      };

    } catch (error) {
      console.error("Erreur création rotation:", error);
      throw error;
    }
  }

  // Exécuter le transfert Wave (simulation pour l'instant)
  static async executerTransfertWave(rotation, beneficiaire) {
    try {
      // TODO: Intégration réelle avec API Wave
      // Pour l'instant, nous simulons le transfert
      
      const referenceTransfert = `WAVE_${Date.now()}_${rotation.id}`;
      
      // Simuler un délai de traitement
      await new Promise(resolve => setTimeout(resolve, 2000));

      // Mettre à jour la rotation avec la référence
      await rotation.update({
        referenceTransfert: referenceTransfert,
        statut: 'termine'
      });

      // Mettre à jour la transaction
      await Transaction.update(
        {
          statut: 'success',
          reference: referenceTransfert,
          dateTransaction: new Date()
        },
        {
          where: {
            GroupeId: rotation.GroupeId,
            MembreId: rotation.BeneficiaireId,
            type: 'transfert',
            statut: 'pending'
          }
        }
      );

      return {
        success: true,
        reference: referenceTransfert,
        message: "Transfert effectué avec succès"
      };

    } catch (error) {
      console.error("Erreur transfert Wave:", error);
      throw error;
    }
  }

  // Vérifier et lancer automatiquement les rotations en attente
  static async verifierRotationsEnAttente() {
    try {
      const groupes = await Groupe.findAll({
        where: {
          statut: 'actif'
        }
      });

      for (const groupe of groupes) {
        const cycleActuel = groupe.cycleActuel || 1;
        
        const estComplete = await this.verifierContributionsCompletees(groupe.id, cycleActuel);
        
        if (estComplete) {
          // Vérifier si la rotation n'existe pas déjà
          const rotationExistante = await Rotation.findOne({
            where: {
              GroupeId: groupe.id,
              cycleNumber: cycleActuel
            }
          });

          if (!rotationExistante) {
            await this.creerRotation(groupe.id, cycleActuel);
            console.log(`Rotation automatique créée pour le groupe ${groupe.id}, cycle ${cycleActuel}`);
          }
        }
      }
    } catch (error) {
      console.error("Erreur vérification rotations:", error);
    }
  }
}

module.exports = RotationService;
