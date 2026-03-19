const { DataTypes } = require("sequelize");
const sequelize = require("../config/database");

const User = sequelize.define("User", {

  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },

  nom: {
    type: DataTypes.STRING
  },

  prenom: {
    type: DataTypes.STRING
  },

  telephone: {
    type: DataTypes.STRING,
    unique: true
  },

  password: {
    type: DataTypes.STRING,
    allowNull: false
  },

  role: {
    type: DataTypes.ENUM("super_admin", "admin", "membre"),
    defaultValue: "membre"
  }

});

module.exports = User;