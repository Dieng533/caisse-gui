const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");
const { v4: uuidv4 } = require("uuid");

const Groupe = sequelize.define(
  "Groupe",
  {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },

    nom: {
      type: DataTypes.STRING,
      allowNull: false,
      validate: {
        notEmpty: true
      }
    },

    montantCotisation: {
      type: DataTypes.INTEGER,
      allowNull: false,
      validate: {
        min: 100
      }
    },

    nombreMembres: {
      type: DataTypes.INTEGER,
      allowNull: false,
      validate: {
        min: 2
      }
    },

    frequence: {
      type: DataTypes.ENUM("journalier", "hebdomadaire", "mensuel", "trimestriel", "annuel"),
      allowNull: false
    },

    inviteCode: {
      type: DataTypes.STRING,
      unique: true,
      defaultValue: () => uuidv4().substring(0, 6).toUpperCase()
    }
  },
  {
    timestamps: true
  }
);

module.exports = Groupe;