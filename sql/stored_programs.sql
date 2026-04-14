USE sqlchain;

DROP VIEW IF EXISTS account_transaction_summary;
CREATE VIEW account_transaction_summary AS
SELECT
    a.account_address,
    a.balance,
    COUNT(t.transaction_hash) AS total_transactions,
    COALESCE(SUM(t.amount), 0) AS total_transaction_amount
FROM accounts a
LEFT JOIN transactions t
    ON a.account_address = t.sender_address
    OR a.account_address = t.receiver_address
GROUP BY a.account_address, a.balance;

DROP FUNCTION IF EXISTS fn_total_transactions_for_block;
DELIMITER //
CREATE FUNCTION fn_total_transactions_for_block(p_block_hash VARCHAR(64))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_total INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_total
    FROM transactions
    WHERE block_hash = p_block_hash;

    RETURN v_total;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_transfer_amount;
DELIMITER //
CREATE PROCEDURE sp_transfer_amount(
    IN p_txn_hash VARCHAR(64),
    IN p_sender VARCHAR(64),
    IN p_receiver VARCHAR(64),
    IN p_amount DECIMAL(18, 2),
    IN p_data VARCHAR(255)
)
BEGIN
    DECLARE v_sender_balance DECIMAL(18, 2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT balance
    INTO v_sender_balance
    FROM accounts
    WHERE account_address = p_sender
    FOR UPDATE;

    IF v_sender_balance IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sender account does not exist';
    END IF;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transaction amount must be positive';
    END IF;

    IF v_sender_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_address = p_sender;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_address = p_receiver;

    INSERT INTO transactions (
        transaction_hash, sender_address, receiver_address, amount, data, block_hash
    ) VALUES (
        p_txn_hash, p_sender, p_receiver, p_amount, p_data, NULL
    );

    COMMIT;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_refresh_miner_counts;
DELIMITER //
CREATE PROCEDURE sp_refresh_miner_counts()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_miner VARCHAR(64);
    DECLARE v_count INT;

    DECLARE miner_cursor CURSOR FOR
        SELECT miner_address FROM miners;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN miner_cursor;

    miner_loop: LOOP
        FETCH miner_cursor INTO v_miner;
        IF done = 1 THEN
            LEAVE miner_loop;
        END IF;

        SELECT COUNT(*)
        INTO v_count
        FROM blocks
        WHERE miner_address = v_miner;

        UPDATE miners
        SET total_blocks_mined = v_count
        WHERE miner_address = v_miner;
    END LOOP;

    CLOSE miner_cursor;
END //
DELIMITER ;

DROP TRIGGER IF EXISTS trg_after_block_insert;
DELIMITER //
CREATE TRIGGER trg_after_block_insert
AFTER INSERT ON blocks
FOR EACH ROW
BEGIN
    UPDATE miners
    SET total_blocks_mined = total_blocks_mined + 1
    WHERE miner_address = NEW.miner_address;

    UPDATE accounts
    SET balance = balance + NEW.reward
    WHERE account_address = NEW.miner_address;
END //
DELIMITER ;
