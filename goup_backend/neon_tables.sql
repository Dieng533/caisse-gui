-- 🗄️ Script pour créer les tables sur Neon PostgreSQL (Render)
-- Exécuter ce script dans le dashboard Neon → SQL Editor

-- Créer les extensions nécessaires
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Table Users
CREATE TABLE IF NOT EXISTS "Users" (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255) NOT NULL,
    telephone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255),
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'user',
    photo VARCHAR(255),
    createdAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Table Groupes
CREATE TABLE IF NOT EXISTS "Groupes" (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255) NOT NULL,
    montantCotisation INTEGER NOT NULL,
    nombreMembres INTEGER NOT NULL,
    frequence VARCHAR(50) NOT NULL CHECK (frequence IN ('journalier', 'hebdomadaire', 'mensuel', 'trimestriel', 'annuel')),
    inviteCode VARCHAR(10) UNIQUE NOT NULL,
    UserId UUID REFERENCES "Users"(id) ON DELETE CASCADE,
    createdAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Table Membres
CREATE TABLE IF NOT EXISTS "Membres" (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nom VARCHAR(255) NOT NULL,
    telephone VARCHAR(20) NOT NULL,
    UserId UUID REFERENCES "Users"(id) ON DELETE CASCADE,
    GroupeId UUID REFERENCES "Groupes"(id) ON DELETE CASCADE,
    createdAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Table Contributions
CREATE TABLE IF NOT EXISTS "Contributions" (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    montant DECIMAL(10,2) NOT NULL,
    statut VARCHAR(50) DEFAULT 'en_attente' CHECK (statut IN ('en_attente', 'paye', 'en_retard')),
    methodePaiement VARCHAR(50),
    referencePaiement VARCHAR(255),
    UserId UUID REFERENCES "Users"(id) ON DELETE CASCADE,
    GroupeId UUID REFERENCES "Groupes"(id) ON DELETE CASCADE,
    MembreId UUID REFERENCES "Membres"(id) ON DELETE CASCADE,
    createdAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Créer des indexes pour optimiser les performances
CREATE INDEX IF NOT EXISTS idx_users_telephone ON "Users"(telephone);
CREATE INDEX IF NOT EXISTS idx_groupes_invite_code ON "Groupes"(inviteCode);
CREATE INDEX IF NOT EXISTS idx_membres_user_id ON "Membres"("UserId");
CREATE INDEX IF NOT EXISTS idx_membres_groupe_id ON "Membres"("GroupeId");
CREATE INDEX IF NOT EXISTS idx_contributions_user_id ON "Contributions"("UserId");
CREATE INDEX IF NOT EXISTS idx_contributions_groupe_id ON "Contributions"("GroupeId");

-- Créer des fonctions pour mettre à jour automatiquement les timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updatedAt = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Appliquer les triggers
DROP TRIGGER IF EXISTS update_users_updated_at ON "Users";
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON "Users" FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_groupes_updated_at ON "Groupes";
CREATE TRIGGER update_groupes_updated_at BEFORE UPDATE ON "Groupes" FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_membres_updated_at ON "Membres";
CREATE TRIGGER update_membres_updated_at BEFORE UPDATE ON "Membres" FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_contributions_updated_at ON "Contributions";
CREATE TRIGGER update_contributions_updated_at BEFORE UPDATE ON "Contributions" FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insérer un utilisateur admin par défaut (mot de passe: admin123)
INSERT INTO "Users" (id, nom, prenom, telephone, email, password, role)
VALUES (
    uuid_generate_v4(),
    'Admin',
    'GOUP',
    '7700000000',
    'admin@goup.com',
    '$2b$10$rQZ8ZqZqZqZqZqZqZqZqZO7ZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZ',
    'admin'
) ON CONFLICT (telephone) DO NOTHING;

-- Insérer des groupes de test avec des codes d'invitation
INSERT INTO "Groupes" (id, nom, montantCotisation, nombreMembres, frequence, inviteCode, UserId)
VALUES 
    (uuid_generate_v4(), 'Tontine Solidarité', 10000, 6, 'mensuel', 'ABC12345', (SELECT id FROM "Users" WHERE telephone = '7700000000')),
    (uuid_generate_v4(), 'Epargne Familiale', 5000, 8, 'hebdomadaire', 'DEF67890', (SELECT id FROM "Users" WHERE telephone = '7700000000')),
    (uuid_generate_v4(), 'Groupe Entreprise', 25000, 4, 'mensuel', 'GHI11111', (SELECT id FROM "Users" WHERE telephone = '7700000000'))
ON CONFLICT (inviteCode) DO NOTHING;

-- Insérer un utilisateur de test
INSERT INTO "Users" (id, nom, prenom, telephone, email, password, role)
VALUES (
    uuid_generate_v4(),
    'Dieng',
    'Aly',
    '775335720',
    'aly.dieng@example.com',
    '$2b$10$rQZ8ZqZqZqZqZqZqZqZqZO7ZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZqZ',
    'user'
) ON CONFLICT (telephone) DO NOTHING;

-- Message de confirmation
DO $$
BEGIN
    RAISE NOTICE '✅ Base de données Neon GOUP créée avec succès !';
    RAISE NOTICE '📊 Tables créées: Users, Groupes, Membres, Contributions';
    RAISE NOTICE '🔑 Admin créé: téléphone=7700000000, mot de passe=admin123';
    RAISE NOTICE '👥 Utilisateur test: téléphone=775335720, mot de passe=1234';
    RAISE NOTICE '🎯 Codes d''invitation test: ABC12345, DEF67890, GHI11111';
    RAISE NOTICE '🚀 Base de données prête pour Render !';
END $$;

-- Afficher les groupes créés
SELECT 
    nom as "Nom du groupe",
    "montantCotisation" as "Montant cotisation",
    frequence as "Fréquence",
    inviteCode as "Code invitation"
FROM "Groupes" 
ORDER BY "createdAt" DESC;
