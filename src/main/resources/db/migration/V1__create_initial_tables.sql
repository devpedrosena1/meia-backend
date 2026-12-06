CREATE TABLE users (
                       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                       name VARCHAR(150) NOT NULL,
                       email VARCHAR(255) NOT NULL UNIQUE,
                       password_hash VARCHAR(255) NOT NULL,
                       cnpj VARCHAR(14) UNIQUE,
                       mei_opening_date DATE,
                       annual_limit NUMERIC(12, 2) NOT NULL DEFAULT 81000.00,
                       created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE accounts (
                          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                          user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                          name VARCHAR(100) NOT NULL,
                          scope VARCHAR(2) NOT NULL CHECK (scope IN ('PF', 'PJ')),
                          initial_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
                          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE categories (
                            id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                            user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                            name VARCHAR(100) NOT NULL,
                            type VARCHAR(10) NOT NULL CHECK (type IN ('INCOME', 'EXPENSE')),
                            color VARCHAR(7),
                            created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                            UNIQUE (user_id, name, type)
);

CREATE TABLE transactions (
                              id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                              user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                              account_id UUID NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
                              category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
                              type VARCHAR(10) NOT NULL CHECK (type IN ('INCOME', 'EXPENSE')),
                              amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
                              description VARCHAR(255) NOT NULL,
                              transaction_date DATE NOT NULL,
                              status VARCHAR(10) NOT NULL DEFAULT 'PAID' CHECK (status IN ('PAID', 'PENDING')),
                              created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE das_obligations (
                                 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                 reference_month VARCHAR(7) NOT NULL,
                                 due_date DATE NOT NULL,
                                 amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
                                 status VARCHAR(10) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'PAID', 'OVERDUE')),
                                 paid_at TIMESTAMPTZ,
                                 transaction_id UUID REFERENCES transactions(id) ON DELETE SET NULL,
                                 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                 UNIQUE (user_id, reference_month)
);

-- Índices para acelerar as consultas principais por usuário e data
CREATE INDEX idx_accounts_user_id ON accounts(user_id);
CREATE INDEX idx_categories_user_id ON categories(user_id);
CREATE INDEX idx_transactions_user_date ON transactions(user_id, transaction_date DESC);
CREATE INDEX idx_das_obligations_user_id ON das_obligations(user_id);