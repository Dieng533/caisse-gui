const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const Tour = sequelize.define("Tour", {

  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },

  ordre: {
    type: DataTypes.INTEGER
  },

  statut: {
    type: DataTypes.STRING,
    defaultValue: "en_attente"
  }

});

module.exports = Tour;