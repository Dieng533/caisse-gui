const axios = require('axios');
const crypto = require('crypto');
const { Contribution, Transaction, AuditLog } = require('../models');

class WaveService {
  constructor() {
    // Configuration Wave (à remplacer avec les vraies clés)
    this.apiKey = process.env.WAVE_API_KEY;
    this.apiSecret = process.env.WAVE_API_SECRET;
    this.baseUrl = 'https://api.wave.com/v1';
    this.webhookSecret = process.env.WAVE_WEBHOOK_SECRET;
  }

  // Générer une signature pour le webhook
  genererSignature(payload) {
    return crypto
      .createHmac('sha256', this.webhookSecret)
      .update(JSON.stringify(payload))
      .digest('hex');
  }

  // Vérifier la signature du webhook
  verifierSignature(payload, signature) {
    const signatureAttendue = this.genererSignature(payload);
    return crypto.timingSafeEqual(
      Buffer.from(signature),
      Buffer.from(signatureAttendue)
    );
  }

  // Initier un paiement Wave
  async initierPaiement(montant, telephone, description) {
    try {
      const payload = {
        amount: montant,
        currency: 'XOF',
        recipient: {
          type: 'phone',
          value: telephone
        },
        description: description,
        callback_url: `${process.env.BASE_URL}/api/wave/webhook`,
        merchant_reference: `GOUP_${Date.now()}`
      };

      const response = await axios.post(`${this.baseUrl}/checkout/create`, payload, {
        headers: {
          'Authorization': `Bearer ${this.apiKey}`,
          'Content-Type': 'application/json'
        }
      });

      return {
        success: true,
        paymentId: response.data.id,
        paymentUrl: response.data.payment_url,
        reference: response.data.merchant_reference
      };

    } catch (error) {
      console.error('Erreur initiation paiement Wave:', error.response?.data || error.message);
      throw new Error('Échec de l\'initialisation du paiement Wave');
    }
  }

  // Vérifier le statut d'un paiement
  async verifierStatutPaiement(paymentId) {
    try {
      const response = await axios.get(`${this.baseUrl}/checkout/${paymentId}`, {
        headers: {
          'Authorization': `Bearer ${this.apiKey}`
        }
      });

      return {
        success: true,
        status: response.data.status,
        amount: response.data.amount,
        reference: response.data.merchant_reference
      };

    } catch (error) {
      console.error('Erreur vérification statut:', error.response?.data || error.message);
      throw new Error('Échec de la vérification du statut');
    }
  }

  // Traiter le webhook Wave
  async traiterWebhook(payload, signature) {
    try {
      // Vérifier la signature
      if (!this.verifierSignature(payload, signature)) {
        throw new Error('Signature invalide');
      }

      const { event_type, data } = payload;

      switch (event_type) {
        case 'checkout.succeeded':
          await this.paiementReussi(data);
          break;
        case 'checkout.failed':
          await this.paiementEchoue(data);
          break;
        case 'checkout.pending':
          await this.paiementEnAttente(data);
          break;
        default:
          console.log('Événement non traité:', event_type);
      }

      return { success: true };

    } catch (error) {
      console.error('Erreur traitement webhook:', error);
      throw error;
    }
  }

  // Traiter un paiement réussi
  async paiementReussi(data) {
    try {
      const { merchant_reference, amount, payment_id } = data;

      // Mettre à jour la contribution
      const contribution = await Contribution.findOne({
        where: { referenceWave: merchant_reference }
      });

      if (contribution) {
        await contribution.update({
          statut: 'success',
          datePaiement: new Date()
        });

        // Créer la transaction
        await Transaction.create({
          type: 'contribution',
          montant: amount,
          reference: payment_id,
          statut: 'success',
          dateTransaction: new Date(),
          description: `Paiement contribution ${merchant_reference}`,
          GroupeId: contribution.GroupeId,
          MembreId: contribution.MembreId
        });

        // Log d'audit
        await AuditLog.create({
          action: 'PAIEMENT_REUSSI',
          entity: 'Contribution',
          entityId: contribution.id,
          nouvelleValeur: { statut: 'success', montant: amount }
        });

        console.log(`Paiement réussi: ${merchant_reference}`);
      }

    } catch (error) {
      console.error('Erreur paiement réussi:', error);
    }
  }

  // Traiter un paiement échoué
  async paiementEchoue(data) {
    try {
      const { merchant_reference, amount } = data;

      const contribution = await Contribution.findOne({
        where: { referenceWave: merchant_reference }
      });

      if (contribution) {
        await contribution.update({
          statut: 'failed'
        });

        // Log d'audit
        await AuditLog.create({
          action: 'PAIEMENT_ECHOUE',
          entity: 'Contribution',
          entityId: contribution.id,
          nouvelleValeur: { statut: 'failed', montant: amount }
        });

        console.log(`Paiement échoué: ${merchant_reference}`);
      }

    } catch (error) {
      console.error('Erreur paiement échoué:', error);
    }
  }

  // Traiter un paiement en attente
  async paiementEnAttente(data) {
    try {
      const { merchant_reference, amount } = data;

      const contribution = await Contribution.findOne({
        where: { referenceWave: merchant_reference }
      });

      if (contribution) {
        await contribution.update({
          statut: 'pending'
        });

        console.log(`Paiement en attente: ${merchant_reference}`);
      }

    } catch (error) {
      console.error('Erreur paiement en attente:', error);
    }
  }

  // Créer une contribution et initier le paiement
  async creerContributionEtPayer(groupeId, membreId, montant, cycleNumber) {
    try {
      const reference = `GOUP_CONTRIB_${Date.now()}_${membreId}`;

      // Créer la contribution
      const contribution = await Contribution.create({
        montant: montant,
        statut: 'pending',
        referenceWave: reference,
        cycleNumber: cycleNumber,
        GroupeId: groupeId,
        MembreId: membreId
      });

      // Log d'audit
      await AuditLog.create({
        action: 'CONTRIBUTION_CREE',
        entity: 'Contribution',
        entityId: contribution.id,
        nouvelleValeur: { montant, cycleNumber, statut: 'pending' }
      });

      return {
        success: true,
        contribution: contribution,
        reference: reference
      };

    } catch (error) {
      console.error('Erreur création contribution:', error);
      throw error;
    }
  }
}

module.exports = new WaveService();