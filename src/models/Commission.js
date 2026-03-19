module.exports = (sequelize, DataTypes) => {
  const Commission = sequelize.define('Commission', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    cycleNumber: {
      type: DataTypes.INTEGER,
      allowNull: false
    },
    montant: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false
    },
    typeCommission: {
      type: DataTypes.ENUM('fixe'),
      defaultValue: 'fixe'
    },
    dateCommission: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW
    },
    GroupeId: {
      type: DataTypes.UUID,
      allowNull: false
    }
  });

  return Commission;
};
