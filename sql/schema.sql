CREATE DATABASE IF NOT EXISTS sqlchain;
USE sqlchain;

CREATE TABLE IF NOT EXISTS accounts (
    account_address VARCHAR(64) PRIMARY KEY,
    balance DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_account_balance CHECK (balance >= 0)
);

CREATE TABLE IF NOT EXISTS miners (
    miner_address VARCHAR(64) PRIMARY KEY,
    total_blocks_mined INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_miners_account
        FOREIGN KEY (miner_address) REFERENCES accounts(account_address)
        ON DELETE CASCADE,
    CONSTRAINT chk_total_blocks_mined CHECK (total_blocks_mined >= 0)
);

CREATE TABLE IF NOT EXISTS blocks (
    block_hash VARCHAR(64) PRIMARY KEY,
    block_id INT NOT NULL UNIQUE,
    miner_address VARCHAR(64) NOT NULL,
    reward DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    difficulty INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_blocks_miner
        FOREIGN KEY (miner_address) REFERENCES miners(miner_address)
        ON DELETE RESTRICT,
    CONSTRAINT chk_block_reward CHECK (reward >= 0),
    CONSTRAINT chk_block_difficulty CHECK (difficulty >= 1)
);

CREATE TABLE IF NOT EXISTS transactions (
    transaction_hash VARCHAR(64) PRIMARY KEY,
    sender_address VARCHAR(64) NULL,
    receiver_address VARCHAR(64) NOT NULL,
    txn_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(18, 2) NOT NULL,
    data VARCHAR(255),
    block_hash VARCHAR(64) NULL,
    CONSTRAINT fk_txn_sender
        FOREIGN KEY (sender_address) REFERENCES accounts(account_address)
        ON DELETE SET NULL,
    CONSTRAINT fk_txn_receiver
        FOREIGN KEY (receiver_address) REFERENCES accounts(account_address)
        ON DELETE RESTRICT,
    CONSTRAINT fk_txn_block
        FOREIGN KEY (block_hash) REFERENCES blocks(block_hash)
        ON DELETE SET NULL,
    CONSTRAINT chk_txn_amount CHECK (amount > 0)
);
