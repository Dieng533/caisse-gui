module.exports = (sequelize, DataTypes) => {
  const Contribution = sequelize.define('Contribution', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    montant: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false
    },
    statut: {
      type: DataTypes.ENUM('pending', 'success', 'failed'),
      defaultValue: 'pending'
    },
    datePaiement: {
      type: DataTypes.DATE,
      allowNull: true
    },
    referenceWave: {
      type: DataTypes.STRING,
      allowNull: true
    },
    cycleNumber: {
      type: DataTypes.INTEGER,
      allowNull: false
    },
    GroupeId: {
      type: DataTypes.UUID,
      allowNull: false
    },
    MembreId: {
      type: DataTypes.UUID,
      allowNull: false
    }
  });

  return Contribution;
};
