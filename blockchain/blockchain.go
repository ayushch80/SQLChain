package blockchain

import (
	"database/sql"
	"fmt"

	"github.com/ayushch80/SQLChain/database"
)

const MAX_REWARD = 100
const BASE_DIFFICULTY = 1
const DIFFICULTY_INCREASE_FACTOR = 5 // After how many blocks difficulty will increase
const REWARD_DECREASE_FACTOR = 1000  // After how many blocks reward will be halved

const MIN_TXNS = 0  // Minimum no. of txns before mining of block starts
const MAX_TXNS = 10 // Maximum no. of txns in a block

func IsNewChain(db *sql.DB, dbName string) (bool, error) {
	// check if tables exist
	// 1. accounts
	// 2. transactions
	// 3. blocks
	// 4. miners

	tables, err := database.GetTableNames(db, dbName)
	if err != nil {
		return false, err
	}

	fmt.Println(tables)

	if len(tables) == 0 {
		return true, nil
	}

	var numValidTables int
	for _, table := range tables {
		switch table {
		case "accounts", "transactions", "blocks", "miners":
			numValidTables++
		default:
			if err := database.DeleteTable(db, table); err != nil {
				return false, err
			}
		}
	}

	if numValidTables != 4 {
		return true, nil
	}

	return false, nil
}

func InitDB(db *sql.DB) error {
	statements := []string{
		`CREATE TABLE IF NOT EXISTS accounts (
			address VARCHAR(64) PRIMARY KEY,
			balance DECIMAL(18, 2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0)
		)`,
		`CREATE TABLE IF NOT EXISTS miners (
			miner_address VARCHAR(64) PRIMARY KEY,
			total_blocks_mined INT NOT NULL DEFAULT 0 CHECK (total_blocks_mined >= 0),
			CONSTRAINT fk_miners_account
				FOREIGN KEY (miner_address) REFERENCES accounts(address)
				ON DELETE CASCADE
		)`,
		`CREATE TABLE IF NOT EXISTS blocks (
			block_hash VARCHAR(64) PRIMARY KEY,
			id INT NOT NULL UNIQUE,
			miner_address VARCHAR(64) NOT NULL,
			reward DECIMAL(18, 2) NOT NULL DEFAULT 0.00 CHECK (reward >= 0),
			difficulty INT NOT NULL DEFAULT 1 CHECK (difficulty >= 1),
			created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
			CONSTRAINT fk_blocks_miner
				FOREIGN KEY (miner_address) REFERENCES miners(miner_address)
				ON DELETE RESTRICT
		)`,
		`CREATE TABLE IF NOT EXISTS transactions (
			txn_hash VARCHAR(64) PRIMARY KEY,
			sender_address VARCHAR(64) NULL,
			receiver_address VARCHAR(64) NOT NULL,
			amount DECIMAL(18, 2) NOT NULL CHECK (amount > 0),
			data TEXT,
			block_hash VARCHAR(64) NULL,
			txn_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
			CONSTRAINT fk_transactions_sender
				FOREIGN KEY (sender_address) REFERENCES accounts(address)
				ON DELETE SET NULL,
			CONSTRAINT fk_transactions_receiver
				FOREIGN KEY (receiver_address) REFERENCES accounts(address)
				ON DELETE RESTRICT,
			CONSTRAINT fk_transactions_block
				FOREIGN KEY (block_hash) REFERENCES blocks(block_hash)
				ON DELETE SET NULL
		)`,
	}

	return database.ExecStatements(db, statements)
}
