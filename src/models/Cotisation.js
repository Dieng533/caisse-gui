const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const Cotisation = sequelize.define("Cotisation", {

  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },

  montant: {
    type: DataTypes.INTEGER,
    allowNull: false
  },

  commission: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },

  datePaiement: {
    type: DataTypes.DATE
  },

  statut: {
    type: DataTypes.STRING,
    defaultValue: "en_attente"
  },

  transactionId: {
    type: DataTypes.STRING
  }

});

module.exports = Cotisation;