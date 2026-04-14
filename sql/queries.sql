USE sqlchain;

-- DML
INSERT INTO accounts (account_address, balance) VALUES ('ACC005', 400.00);
UPDATE accounts SET balance = balance + 50.00 WHERE account_address = 'ACC005';
DELETE FROM transactions WHERE transaction_hash = 'TEMP_TXN';

-- DQL
SELECT * FROM accounts;
SELECT * FROM transactions WHERE amount > 40.00;

-- Aggregate functions
SELECT COUNT(*) AS total_accounts FROM accounts;
SELECT SUM(amount) AS total_transferred FROM transactions;
SELECT AVG(amount) AS average_transaction_amount FROM transactions;
SELECT MAX(balance) AS highest_balance FROM accounts;
SELECT MIN(balance) AS lowest_balance FROM accounts;

-- Joins
SELECT b.block_id, b.block_hash, m.miner_address, a.balance
FROM blocks b
JOIN miners m ON b.miner_address = m.miner_address
JOIN accounts a ON m.miner_address = a.account_address;

SELECT t.transaction_hash, t.amount, s.account_address AS sender, r.account_address AS receiver
FROM transactions t
LEFT JOIN accounts s ON t.sender_address = s.account_address
JOIN accounts r ON t.receiver_address = r.account_address;

-- Subqueries
SELECT account_address, balance
FROM accounts
WHERE balance > (
    SELECT AVG(balance) FROM accounts
);

SELECT transaction_hash, amount
FROM transactions
WHERE block_hash IN (
    SELECT block_hash FROM blocks WHERE reward >= 100.00
);

-- Set operations
SELECT account_address AS actor
FROM accounts
UNION
SELECT miner_address AS actor
FROM miners;

SELECT account_address
FROM accounts
WHERE account_address IN (
    SELECT miner_address FROM miners
);

SELECT account_address
FROM accounts
WHERE account_address NOT IN (
    SELECT miner_address FROM miners
);

-- View usage
CREATE OR REPLACE VIEW miner_block_summary AS
SELECT m.miner_address, COUNT(b.block_hash) AS block_count, COALESCE(SUM(b.reward), 0) AS total_reward
FROM miners m
LEFT JOIN blocks b ON m.miner_address = b.miner_address
GROUP BY m.miner_address;

SELECT * FROM miner_block_summary;

-- TCL
START TRANSACTION;
INSERT INTO transactions (
    transaction_hash, sender_address, receiver_address, amount, data, block_hash
) VALUES (
    'TXN005HASH', 'ACC001', 'ACC003', 30.00, 'Transaction inside TCL demo', NULL
);
SAVEPOINT after_insert;
UPDATE accounts SET balance = balance - 30.00 WHERE account_address = 'ACC001';
ROLLBACK TO after_insert;
COMMIT;

-- DCL
-- Run as a privileged MySQL user if needed.
-- CREATE USER 'sqlchain_user'@'localhost' IDENTIFIED BY 'sqlchain123';
-- GRANT SELECT, INSERT, UPDATE ON sqlchain.* TO 'sqlchain_user'@'localhost';
-- REVOKE DELETE ON sqlchain.* FROM 'sqlchain_user'@'localhost';
