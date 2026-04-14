# SQLChain DBMS Working Project

## Scope

This is a working-state DBMS project built around a simple SQL-based blockchain model in Go. It is intentionally not a full production blockchain. The goal is to keep the application runnable while covering the academic DBMS components requested for a project file or viva.

## Problem Domain

The system stores blockchain-style data in relational form:

- `Account(account_address, balance, transactions)`
- `Transaction(transaction_hash, time, amount, data)`
- `Block(miner, transactions, id, hash)`
- `Miner(account, mined_blocks)`

The multivalued attributes `transactions` and `mined_blocks` are not stored directly in the final schema. They are represented through relationships so the design remains normalized.

## ER Diagram

```mermaid
erDiagram
    ACCOUNTS {
        varchar account_address PK
        decimal balance
    }

    MINERS {
        varchar miner_address PK, FK
        int total_blocks_mined
    }

    BLOCKS {
        varchar block_hash PK
        int block_id UK
        varchar miner_address FK
        decimal reward
        int difficulty
        timestamp created_at
    }

    TRANSACTIONS {
        varchar transaction_hash PK
        varchar sender_address FK
        varchar receiver_address FK
        timestamp txn_time
        decimal amount
        varchar data
        varchar block_hash FK
    }

    ACCOUNTS ||--o| MINERS : "may be"
    MINERS ||--o{ BLOCKS : mines
    BLOCKS ||--o{ TRANSACTIONS : contains
    ACCOUNTS ||--o{ TRANSACTIONS : sends
    ACCOUNTS ||--o{ TRANSACTIONS : receives
```

## Relational Schema

- `ACCOUNTS(account_address PK, balance)`
- `MINERS(miner_address PK/FK -> ACCOUNTS.account_address, total_blocks_mined)`
- `BLOCKS(block_hash PK, block_id UNIQUE, miner_address FK -> MINERS.miner_address, reward, difficulty, created_at)`
- `TRANSACTIONS(transaction_hash PK, sender_address FK -> ACCOUNTS.account_address, receiver_address FK -> ACCOUNTS.account_address, txn_time, amount, data, block_hash FK -> BLOCKS.block_hash)`

## Constraints

- Primary keys on every table.
- Foreign keys between miners/accounts, blocks/miners, transactions/accounts, and transactions/blocks.
- `balance >= 0`
- `amount > 0`
- `reward >= 0`
- `difficulty >= 1`
- `total_blocks_mined >= 0`

These are implemented in [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql).

## DDL, DML, DQL, DCL, TCL

- DDL: table creation in [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql)
- DML: insert, update, delete examples in [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- DQL: select queries in [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- DCL: grant and revoke examples in [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- TCL: transaction, savepoint, rollback, commit in [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)

## Joins, Subqueries, Views, Set Operations, Aggregates

Implemented in [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql) and [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql):

- Inner join between `blocks`, `miners`, and `accounts`
- Left join for sender/receiver transaction listing
- Subquery using average balance
- Subquery using qualifying blocks
- Set-style queries for union, intersection-style, and difference-style results
- Aggregate functions: `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`
- Views:
  - `miner_block_summary`
  - `account_transaction_summary`

## Stored Procedures, Functions, Cursors, Triggers, Exception Handling

Implemented in [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql):

- Procedure `sp_transfer_amount(...)`
  - Uses transaction control
  - Performs balance checks
  - Uses exception handling with `EXIT HANDLER`
- Function `fn_total_transactions_for_block(...)`
- Cursor procedure `sp_refresh_miner_counts()`
- Trigger `trg_after_block_insert`

## Relational Algebra

1. Accounts with balance above average:

`σ balance > avg(balance) (ACCOUNTS)`

2. Blocks with miner account details:

`BLOCKS ⨝ BLOCKS.miner_address = MINERS.miner_address MINERS ⨝ MINERS.miner_address = ACCOUNTS.account_address ACCOUNTS`

3. Transaction hashes for block `BLK001HASH`:

`π transaction_hash (σ block_hash = 'BLK001HASH' (TRANSACTIONS))`

4. All actors who are either accounts or miners:

`π account_address (ACCOUNTS) ∪ π miner_address (MINERS)`

5. Accounts that are not miners:

`π account_address (ACCOUNTS) - π miner_address (MINERS)`

## Tuple Relational Calculus

1. Accounts with balance greater than 1000:

`{ a | ACCOUNTS(a) and a.balance > 1000 }`

2. Transactions mined inside block `BLK002HASH`:

`{ t | TRANSACTIONS(t) and t.block_hash = 'BLK002HASH' }`

3. Miners who have mined at least one block:

`{ m | MINERS(m) and (∃b)(BLOCKS(b) and b.miner_address = m.miner_address) }`

## Domain Relational Calculus

1. Account addresses with positive balance:

`{ <addr> | ∃bal (ACCOUNTS(addr, bal) and bal > 0) }`

2. Receiver accounts of transactions above 50:

`{ <recv> | ∃tx, snd, tm, amt, d, bh (TRANSACTIONS(tx, snd, recv, tm, amt, d, bh) and amt > 50) }`

3. Block hashes mined by account `ACC001`:

`{ <bh> | ∃bid, rw, diff, ct (BLOCKS(bh, bid, 'ACC001', rw, diff, ct)) }`

## Normalization

### 1NF

Original idea contains multivalued attributes like `transactions` in `Account` and `transactions` in `Block`. To reach 1NF, all repeating groups are removed and each attribute stores atomic values only.

### 2NF

After 1NF, each table is given a single-column primary key. Non-key attributes depend on the whole key:

- `balance` depends on `account_address`
- `reward`, `difficulty`, `created_at` depend on `block_hash`
- `amount`, `data`, `txn_time` depend on `transaction_hash`

### 3NF

Transitive dependencies are removed:

- Miner details are separated into `MINERS`
- Block details are separated from account details
- Transaction details are separated from block and account summaries

### 4NF

Independent multivalued facts are separated:

- A miner may mine many blocks
- A block may contain many transactions

These are represented by foreign key relationships instead of repeating attributes.

### 5NF

The schema is decomposed so that relationships are captured without unnecessary redundancy:

- Accounts, miners, blocks, and transactions can be reconstructed by joining their relations
- No extra join dependencies are intentionally stored in denormalized form

## How This Fits the Go Project

The Go code remains minimal and working:

- connects to MySQL
- creates the database if missing
- initializes core tables if this is a new chain

This keeps the project at a practical working-state level instead of becoming a full blockchain implementation.
