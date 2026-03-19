const sequelize = require("../config/database");

// Modèles existants (format direct)
const User = require("./User");
const Groupe = require("./Groupe");
const Membre = require("./Membre");

// Nouveaux modèles (format fonction)
const Contribution = require("./Contribution")(sequelize, require("sequelize").DataTypes); 
const Rotation = require("./Rotation")(sequelize, require("sequelize").DataTypes); 
const Transaction = require("./Transaction")(sequelize, require("sequelize").DataTypes);
const Commission = require("./Commission")(sequelize, require("sequelize").DataTypes);
const AuditLog = require("./AuditLog")(sequelize, require("sequelize").DataTypes);

// RELATIONS COMPLÈTES SELON SPÉCIFICATIONS

// Users et Groupes
User.hasMany(Groupe, { foreignKey: 'UserId', as: 'createdGroups' });
Groupe.belongsTo(User, { foreignKey: 'UserId', as: 'creator' });

// Users et Membres
User.hasMany(Membre, { foreignKey: 'UserId', as: 'memberships' });
Membre.belongsTo(User, { foreignKey: 'UserId', as: 'user' });

// Groupes et Membres
Groupe.hasMany(Membre, { foreignKey: 'GroupeId', as: 'members' });
Membre.belongsTo(Groupe, { foreignKey: 'GroupeId', as: 'groupe' });

// Groupes et Contributions
Groupe.hasMany(Contribution, { foreignKey: 'GroupeId', as: 'contributions' });
Contribution.belongsTo(Groupe, { foreignKey: 'GroupeId', as: 'groupe' });

// Membres et Contributions
Membre.hasMany(Contribution, { foreignKey: 'MembreId', as: 'contributions' });
Contribution.belongsTo(Membre, { foreignKey: 'MembreId', as: 'membre' });

// Groupes et Rotations
Groupe.hasMany(Rotation, { foreignKey: 'GroupeId', as: 'rotations' });
Rotation.belongsTo(Groupe, { foreignKey: 'GroupeId', as: 'groupe' });

// Membres et Rotations (bénéficiaires)
Membre.hasMany(Rotation, { foreignKey: 'BeneficiaireId', as: 'beneficiaireRotations' });
Rotation.belongsTo(Membre, { foreignKey: 'BeneficiaireId', as: 'beneficiaire' });

// Groupes et Transactions
Groupe.hasMany(Transaction, { foreignKey: 'GroupeId', as: 'transactions' });
Transaction.belongsTo(Groupe, { foreignKey: 'GroupeId', as: 'groupe' });

// Membres et Transactions
Membre.hasMany(Transaction, { foreignKey: 'MembreId', as: 'transactions' });
Transaction.belongsTo(Membre, { foreignKey: 'MembreId', as: 'membre' });

// Groupes et Commissions
Groupe.hasMany(Commission, { foreignKey: 'GroupeId', as: 'commissions' });
Commission.belongsTo(Groupe, { foreignKey: 'GroupeId', as: 'groupe' });

// Users et AuditLogs
User.hasMany(AuditLog, { foreignKey: 'UserId', as: 'auditLogs' });
AuditLog.belongsTo(User, { foreignKey: 'UserId', as: 'user' });

module.exports = {
  sequelize,
  User,
  Groupe,
  Membre,
  Contribution,
  Rotation,
  Transaction,
  Commission,
  AuditLog
};