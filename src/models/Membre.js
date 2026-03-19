const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const Membre = sequelize.define("Membre", {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  nom: {
    type: DataTypes.STRING,
    allowNull: false
  },
  telephone: {
    type: DataTypes.STRING,
    allowNull: false
  },
  UserId: {
    type: DataTypes.UUID,
    allowNull: false
  },
  GroupeId: {
    type: DataTypes.UUID,
    allowNull: false
  },
  role: {
    type: DataTypes.STRING,
    defaultValue: "membre"
  },
  aPaye: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  }
}, {
  tableName: "Membres",
  timestamps: true
});

// Les associations sont gérées dans index.js pour éviter les conflits
module.exports = Membre;