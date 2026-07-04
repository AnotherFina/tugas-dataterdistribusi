-- ==========================================================
-- DATABASE FRAGMENTATION DESIGN
-- Case Study: Account, Funds, and Transaction System
-- DBMS: PostgreSQL
-- ==========================================================

-- Hapus schema lama jika sudah ada
-- Catatan: Jalankan bagian ini hanya jika ingin reset ulang database
DROP SCHEMA IF EXISTS transaction_master CASCADE;
DROP SCHEMA IF EXISTS funds_master CASCADE;
DROP SCHEMA IF EXISTS account_master CASCADE;

-- ==========================================================
-- 1. CREATE SCHEMAS
-- ==========================================================

CREATE SCHEMA account_master;
CREATE SCHEMA funds_master;
CREATE SCHEMA transaction_master;

-- ==========================================================
-- 2. ACCOUNT MASTER SCHEMA
-- Vertical Fragmentation:
-- Data customer dipisah menjadi customer_identity dan customer_address
-- ==========================================================

CREATE TABLE account_master.customer_identity (
    customer_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE account_master.customer_address (
    customer_id BIGINT PRIMARY KEY,
    street_address TEXT NOT NULL,
    city VARCHAR(60) NOT NULL,
    province VARCHAR(60) NOT NULL,
    region VARCHAR(20) NOT NULL CHECK (region IN ('WEST', 'CENTRAL', 'EAST')),
    postal_code VARCHAR(10),

    CONSTRAINT fk_customer_address_identity
        FOREIGN KEY (customer_id)
        REFERENCES account_master.customer_identity(customer_id)
        ON DELETE CASCADE
);

CREATE TABLE account_master.account_types (
    account_type_id SMALLSERIAL PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    minimum_balance NUMERIC(18, 2) NOT NULL DEFAULT 0
);

CREATE TABLE account_master.accounts (
    account_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    account_type_id SMALLINT NOT NULL,
    account_number VARCHAR(30) NOT NULL UNIQUE,
    branch_region VARCHAR(20) NOT NULL CHECK (branch_region IN ('WEST', 'CENTRAL', 'EAST')),
    account_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (account_status IN ('ACTIVE', 'INACTIVE', 'BLOCKED')),
    opened_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_accounts_customer
        FOREIGN KEY (customer_id)
        REFERENCES account_master.customer_identity(customer_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_accounts_type
        FOREIGN KEY (account_type_id)
        REFERENCES account_master.account_types(account_type_id)
        ON DELETE RESTRICT
);

-- Index agar pencarian rekening berdasarkan customer lebih cepat
CREATE INDEX idx_accounts_customer_id
ON account_master.accounts(customer_id);

CREATE INDEX idx_accounts_branch_region
ON account_master.accounts(branch_region);

-- ==========================================================
-- 3. FUNDS MASTER SCHEMA
-- Menyimpan saldo rekening
-- ==========================================================

CREATE TABLE funds_master.account_balances (
    balance_id BIGSERIAL PRIMARY KEY,
    account_id BIGINT NOT NULL UNIQUE,
    currency_code CHAR(3) NOT NULL DEFAULT 'IDR',
    available_balance NUMERIC(18, 2) NOT NULL DEFAULT 0
        CHECK (available_balance >= 0),
    hold_balance NUMERIC(18, 2) NOT NULL DEFAULT 0
        CHECK (hold_balance >= 0),
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_balances_account
        FOREIGN KEY (account_id)
        REFERENCES account_master.accounts(account_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_balances_account_id
ON funds_master.account_balances(account_id);

-- ==========================================================
-- 4. TRANSACTION MASTER SCHEMA
-- Horizontal Fragmentation:
-- Tabel transactions dipartisi berdasarkan transaction_date
-- ==========================================================

CREATE TABLE transaction_master.transactions (
    transaction_id BIGINT GENERATED ALWAYS AS IDENTITY,
    transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,

    source_account_id BIGINT,
    destination_account_id BIGINT,

    transaction_type VARCHAR(20) NOT NULL
        CHECK (transaction_type IN ('DEPOSIT', 'WITHDRAW', 'TRANSFER')),

    amount NUMERIC(18, 2) NOT NULL
        CHECK (amount > 0),

    transaction_status VARCHAR(20) NOT NULL DEFAULT 'SUCCESS'
        CHECK (transaction_status IN ('PENDING', 'SUCCESS', 'FAILED')),

    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (transaction_id, transaction_date),

    CONSTRAINT fk_transactions_source_account
        FOREIGN KEY (source_account_id)
        REFERENCES account_master.accounts(account_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_transactions_destination_account
        FOREIGN KEY (destination_account_id)
        REFERENCES account_master.accounts(account_id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_transaction_account_rule
        CHECK (
            (
                transaction_type = 'DEPOSIT'
                AND source_account_id IS NULL
                AND destination_account_id IS NOT NULL
            )
            OR
            (
                transaction_type = 'WITHDRAW'
                AND source_account_id IS NOT NULL
                AND destination_account_id IS NULL
            )
            OR
            (
                transaction_type = 'TRANSFER'
                AND source_account_id IS NOT NULL
                AND destination_account_id IS NOT NULL
                AND source_account_id <> destination_account_id
            )
        )
) PARTITION BY RANGE (transaction_date);

-- ==========================================================
-- 5. CREATE TRANSACTION FRAGMENTS / PARTITIONS
-- ==========================================================

CREATE TABLE transaction_master.transactions_2026_q1
PARTITION OF transaction_master.transactions
FOR VALUES FROM ('2026-01-01') TO ('2026-04-01');

CREATE TABLE transaction_master.transactions_2026_q2
PARTITION OF transaction_master.transactions
FOR VALUES FROM ('2026-04-01') TO ('2026-07-01');

CREATE TABLE transaction_master.transactions_2026_q3
PARTITION OF transaction_master.transactions
FOR VALUES FROM ('2026-07-01') TO ('2026-10-01');

CREATE TABLE transaction_master.transactions_2026_q4
PARTITION OF transaction_master.transactions
FOR VALUES FROM ('2026-10-01') TO ('2027-01-01');

CREATE TABLE transaction_master.transactions_default
PARTITION OF transaction_master.transactions
DEFAULT;

CREATE INDEX idx_transactions_source_account
ON transaction_master.transactions(source_account_id);

CREATE INDEX idx_transactions_destination_account
ON transaction_master.transactions(destination_account_id);

CREATE INDEX idx_transactions_date
ON transaction_master.transactions(transaction_date);

-- ==========================================================
-- 6. LOGICAL HORIZONTAL FRAGMENTATION BY REGION
-- View ini digunakan untuk melihat rekening berdasarkan wilayah
-- ==========================================================

CREATE OR REPLACE VIEW account_master.accounts_west AS
SELECT *
FROM account_master.accounts
WHERE branch_region = 'WEST'
WITH LOCAL CHECK OPTION;

CREATE OR REPLACE VIEW account_master.accounts_central AS
SELECT *
FROM account_master.accounts
WHERE branch_region = 'CENTRAL'
WITH LOCAL CHECK OPTION;

CREATE OR REPLACE VIEW account_master.accounts_east AS
SELECT *
FROM account_master.accounts
WHERE branch_region = 'EAST'
WITH LOCAL CHECK OPTION;

-- ==========================================================
-- 7. INSERT SAMPLE DATA
-- ==========================================================

INSERT INTO account_master.account_types 
(type_name, minimum_balance)
VALUES
('Saving Account', 50000),
('Current Account', 100000),
('Student Account', 0);

INSERT INTO account_master.customer_identity 
(full_name, email, phone)
VALUES
('Budi Santoso', 'budi@example.com', '081234567890'),
('Siti Aminah', 'siti@example.com', '082345678901'),
('Andi Wijaya', 'andi@example.com', '083456789012');

INSERT INTO account_master.customer_address
(customer_id, street_address, city, province, region, postal_code)
VALUES
(1, 'Jl. Merdeka No. 10', 'Jakarta', 'DKI Jakarta', 'WEST', '10110'),
(2, 'Jl. Diponegoro No. 15', 'Bandung', 'Jawa Barat', 'CENTRAL', '40111'),
(3, 'Jl. Ahmad Yani No. 20', 'Surabaya', 'Jawa Timur', 'EAST', '60231');

INSERT INTO account_master.accounts
(customer_id, account_type_id, account_number, branch_region, account_status)
VALUES
(1, 1, 'ACC-001-2026', 'WEST', 'ACTIVE'),
(2, 2, 'ACC-002-2026', 'CENTRAL', 'ACTIVE'),
(3, 3, 'ACC-003-2026', 'EAST', 'ACTIVE');

INSERT INTO funds_master.account_balances
(account_id, currency_code, available_balance, hold_balance)
VALUES
(1, 'IDR', 5000000, 0),
(2, 'IDR', 8500000, 50000),
(3, 'IDR', 2500000, 0);

INSERT INTO transaction_master.transactions
(transaction_date, source_account_id, destination_account_id, transaction_type, amount, transaction_status, description)
VALUES
('2026-01-15', NULL, 1, 'DEPOSIT', 1000000, 'SUCCESS', 'Initial deposit to Budi account'),
('2026-04-20', 1, 2, 'TRANSFER', 500000, 'SUCCESS', 'Transfer from Budi to Siti'),
('2026-08-10', 2, NULL, 'WITHDRAW', 250000, 'SUCCESS', 'Cash withdrawal by Siti'),
('2026-11-05', 3, 1, 'TRANSFER', 300000, 'SUCCESS', 'Transfer from Andi to Budi');