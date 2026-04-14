USE sqlchain;

INSERT INTO accounts (account_address, balance) VALUES
    ('ACC001', 1200.00),
    ('ACC002', 850.00),
    ('ACC003', 640.00),
    ('ACC004', 2500.00)
ON DUPLICATE KEY UPDATE balance = VALUES(balance);

INSERT INTO miners (miner_address, total_blocks_mined) VALUES
    ('ACC001', 0),
    ('ACC004', 0)
ON DUPLICATE KEY UPDATE total_blocks_mined = VALUES(total_blocks_mined);

INSERT INTO blocks (block_hash, block_id, miner_address, reward, difficulty) VALUES
    ('BLK001HASH', 1, 'ACC001', 100.00, 1),
    ('BLK002HASH', 2, 'ACC004', 100.00, 1)
ON DUPLICATE KEY UPDATE
    miner_address = VALUES(miner_address),
    reward = VALUES(reward),
    difficulty = VALUES(difficulty);

INSERT INTO transactions (
    transaction_hash, sender_address, receiver_address, txn_time, amount, data, block_hash
) VALUES
    ('TXN001HASH', 'ACC001', 'ACC002', '2026-04-14 10:00:00', 50.00, 'Initial payment', 'BLK001HASH'),
    ('TXN002HASH', 'ACC002', 'ACC003', '2026-04-14 10:30:00', 25.00, 'Service fee', 'BLK001HASH'),
    ('TXN003HASH', 'ACC004', 'ACC001', '2026-04-14 11:15:00', 75.00, 'Mining reward transfer', 'BLK002HASH'),
    ('TXN004HASH', NULL, 'ACC004', '2026-04-14 12:00:00', 100.00, 'Genesis allocation', 'BLK002HASH')
ON DUPLICATE KEY UPDATE
    sender_address = VALUES(sender_address),
    receiver_address = VALUES(receiver_address),
    txn_time = VALUES(txn_time),
    amount = VALUES(amount),
    data = VALUES(data),
    block_hash = VALUES(block_hash);
