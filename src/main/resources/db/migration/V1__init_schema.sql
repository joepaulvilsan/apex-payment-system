CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. USERS: The identity
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
); 

-- 2. WALLETS: The container for money
-- We store a 'current_balance' for fast reads, but it is NOT the source of truth.
-- The Ledger is the source of truth.
CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    currency VARCHAR(3) NOT NULL DEFAULT 'USD', -- e.g., USD, EUR, INR
    current_balance DECIMAL(19, 4) NOT NULL DEFAULT 0.0000,
    version BIGINT NOT NULL DEFAULT 0, -- For Optimistic Locking (Week 4)
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, currency) -- One wallet per currency per user
);

-- 3. TRANSACTIONS: The "Intent" or "Header"
-- Represents the high-level event "Transfer $50 from A to B"
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reference_id VARCHAR(100) UNIQUE NOT NULL, -- Idempotency Key (Critical for Week 5)
    source_wallet_id UUID REFERENCES wallets(id),
    destination_wallet_id UUID REFERENCES wallets(id),
    amount DECIMAL(19, 4) NOT NULL,
    currency VARCHAR(3) NOT NULL,
    status VARCHAR(20) NOT NULL, -- PENDING, SUCCESS, FAILED
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. LEDGER_ENTRIES: The "Reality" or "Lines"
-- This is the immutable history. Every Transaction has at least 2 entries.
-- Entry 1: Debit Wallet A
-- Entry 2: Credit Wallet B
CREATE TABLE ledger_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id),
    wallet_id UUID NOT NULL REFERENCES wallets(id),
    type VARCHAR(10) NOT NULL, -- DEBIT or CREDIT
    amount DECIMAL(19, 4) NOT NULL, -- Always positive stored here
    balance_after DECIMAL(19, 4) NOT NULL, -- Snapshot of balance after this entry
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Indexing for performance
CREATE INDEX idx_wallet_user ON wallets(user_id);
CREATE INDEX idx_entries_wallet ON ledger_entries(wallet_id);
CREATE INDEX idx_entries_transaction ON ledger_entries(transaction_id);