module.exports = (sequelize, DataTypes) => {
  const Rotation = sequelize.define('Rotation', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    cycleNumber: {
      type: DataTypes.INTEGER,
      allowNull: false
    },
    montantTotal: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false
    },
    montantCommission: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false
    },
    montantNet: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false
    },
    dateRotation: {
      type: DataTypes.DATE,
      allowNull: true
    },
    statut: {
      type: DataTypes.ENUM('en_attente', 'en_cours', 'termine'),
      defaultValue: 'en_attente'
    },
    referenceTransfert: {
      type: DataTypes.STRING,
      allowNull: true
    },
    GroupeId: {
      type: DataTypes.UUID,
      allowNull: false
    },
    BeneficiaireId: {
      type: DataTypes.UUID,
      allowNull: false
    }
  });

  return Rotation;
};
