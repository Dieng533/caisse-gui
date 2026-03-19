module.exports = (sequelize, DataTypes) => {
  const AuditLog = sequelize.define('AuditLog', {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    action: {
      type: DataTypes.STRING,
      allowNull: false
    },
    entity: {
      type: DataTypes.STRING,
      allowNull: false
    },
    entityId: {
      type: DataTypes.UUID,
      allowNull: true
    },
    ancienneValeur: {
      type: DataTypes.JSON,
      allowNull: true
    },
    nouvelleValeur: {
      type: DataTypes.JSON,
      allowNull: true
    },
    adresseIP: {
      type: DataTypes.STRING,
      allowNull: true
    },
    userAgent: {
      type: DataTypes.STRING,
      allowNull: true
    },
    dateAction: {
      type: DataTypes.DATE,
      defaultValue: DataTypes.NOW
    },
    UserId: {
      type: DataTypes.UUID,
      allowNull: true
    }
  });

  return AuditLog;
};
