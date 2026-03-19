module.exports = (sequelize, DataTypes) => {
  const Transaction = sequelize.define('Transaction', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    type: {
      type: DataTypes.ENUM('contribution', 'transfert', 'commission'),
      allowNull: false
    },
    montant: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false
    },
    reference: {
      type: DataTypes.STRING,
      allowNull: true
    },
    statut: {
      type: DataTypes.ENUM('pending', 'success', 'failed'),
      defaultValue: 'pending'
    },
    dateTransaction: {
      type: DataTypes.DATE,
      allowNull: true
    },
    description: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    GroupeId: {
      type: DataTypes.UUID,
      allowNull: false
    },
    MembreId: {
      type: DataTypes.UUID,
      allowNull: true
    }
  });

  return Transaction;
};
