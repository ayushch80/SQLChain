# SQLChain

SQLChain is a simple SQL-backed blockchain project written in Go. It models core blockchain entities such as accounts, miners, blocks, and transactions in a relational database, while keeping the application itself intentionally small and in a working state.

This repository is designed for a DBMS project submission. It demonstrates database design and SQL concepts on top of a lightweight Go program that connects to MySQL and initializes the schema.

## Project Goal

The goal of SQLChain is not to build a production blockchain. The goal is to represent a blockchain-like system using relational database concepts and to cover major DBMS topics in one coherent project, including:

- DDL, DML, DQL, DCL, and TCL
- ER modeling and relational schema design
- Constraints and normalization
- Joins, subqueries, set operations, views, and aggregate functions
- Stored procedures, functions, cursors, triggers, and exception handling
- Relational Algebra, Tuple Relational Calculus, and Domain Relational Calculus

## Tech Stack

- Go
- MySQL
- `go-sql-driver/mysql`

## Current Project State

The project is intentionally kept in a working-state version.

What it currently does:

- Connects to a MySQL server
- Creates the `sqlchain` database if it does not already exist
- Detects whether the blockchain tables are present
- Creates the base schema for accounts, miners, blocks, and transactions

What it does not try to do yet:

- Full blockchain mining logic
- Real cryptographic transaction validation
- Peer-to-peer networking
- Complete wallet management
- Production-grade chain consensus

## Core Entities

The project is based on the following conceptual model:

- `Account(account_address, balance, transactions)`
- `Transaction(transaction_hash, time, amount, data)`
- `Block(miner, transactions, id, hash)`
- `Miner(account, mined_blocks)`

In the final relational design, multivalued attributes such as `transactions` and `mined_blocks` are represented through relationships instead of being stored directly.

## Relational Schema

The implemented schema uses these main relations:

- `accounts(account_address, balance)`
- `miners(miner_address, total_blocks_mined)`
- `blocks(block_hash, block_id, miner_address, reward, difficulty, created_at)`
- `transactions(transaction_hash, sender_address, receiver_address, txn_time, amount, data, block_hash)`

## Repository Structure

- [main.go](/home/ayushch/Desktop/SQLChain/main.go): application entry point
- [blockchain/blockchain.go](/home/ayushch/Desktop/SQLChain/blockchain/blockchain.go): blockchain table initialization logic
- [database/database.go](/home/ayushch/Desktop/SQLChain/database/database.go): MySQL connection and schema helpers
- [wallet/wallet.go](/home/ayushch/Desktop/SQLChain/wallet/wallet.go): minimal wallet utility
- [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql): DDL schema definition
- [sql/sample_data.sql](/home/ayushch/Desktop/SQLChain/sql/sample_data.sql): sample records
- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql): DML, DQL, joins, subqueries, aggregates, set operations, views, TCL, and DCL
- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql): procedures, function, cursor, trigger, and exception handling
- [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md): DBMS project documentation

## DBMS Coverage

This repository covers the required DBMS concepts as follows:

- ER Diagram: [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)
- Relational Schema: [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)
- DDL: [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql)
- DML and DQL: [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- DCL and TCL: [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- Joins, subqueries, views, set operations, aggregate functions: [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- Procedures, functions, cursors, triggers, exception handling: [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)
- Relational Algebra, TRC, DRC, normalization: [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)

## Where Each Topic Is Used

This section maps each requested DBMS topic to the exact part of the repository where it is implemented and explains how it is used.

### 1. DDL

Used in:

- [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql)
- [blockchain/blockchain.go](/home/ayushch/Desktop/SQLChain/blockchain/blockchain.go)

How it is used:

- `CREATE DATABASE` and `CREATE TABLE` statements define the database structure.
- The Go code initializes the schema at runtime for a new chain using SQL table-creation statements.
- Tables created: `accounts`, `miners`, `blocks`, `transactions`.

### 2. DML

Used in:

- [sql/sample_data.sql](/home/ayushch/Desktop/SQLChain/sql/sample_data.sql)
- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `INSERT` is used to add sample accounts, miners, blocks, and transactions.
- `UPDATE` is used to modify balances and miner block counts.
- `DELETE` is included as an example operation in the query file.
- The stored procedure `sp_transfer_amount` performs transactional insert and update operations together.

### 3. DCL

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)

How it is used:

- `GRANT` and `REVOKE` statements are included as examples for database permission control.
- These show how access to the `sqlchain` database can be managed for a separate database user.

### 4. TCL

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `START TRANSACTION`, `SAVEPOINT`, `ROLLBACK TO`, and `COMMIT` are shown in the transaction-control example.
- The stored procedure `sp_transfer_amount` wraps transfer logic inside a transaction and rolls back on SQL exceptions.

### 5. DQL

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)

How it is used:

- `SELECT` queries retrieve account, transaction, miner, and block data.
- Filtering examples are included using `WHERE` conditions and derived result sets.

### 6. ER Diagram

Used in:

- [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)

How it is used:

- The ER diagram models the relationships among `Account`, `Miner`, `Block`, and `Transaction`.
- It shows one-to-many and optional participation relationships, which are later implemented through primary keys and foreign keys in SQL.

### 7. Relational Algebra

Used in:

- [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)

How it is used:

- Algebraic expressions are provided for selection, projection, join, union, and difference operations based on the SQLChain schema.
- These expressions formally represent the same logic later expressed in SQL queries.

### 8. Tuple Relational Calculus

Used in:

- [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)

How it is used:

- Tuple-based logical query expressions are written for accounts, transactions, and miners.
- These demonstrate declarative retrieval without specifying the procedural execution method.

### 9. Domain Relational Calculus

Used in:

- [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)

How it is used:

- Domain-based expressions are used to show queries over attribute values such as addresses, amounts, and block hashes.
- These support the theoretical DBMS section of the project.

### 10. Aggregate Functions

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `COUNT`, `SUM`, `AVG`, `MAX`, and `MIN` are used for account and transaction analysis.
- Aggregates are also used in views such as `miner_block_summary` and `account_transaction_summary`.

### 11. Constraints

Used in:

- [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql)
- [blockchain/blockchain.go](/home/ayushch/Desktop/SQLChain/blockchain/blockchain.go)

How it is used:

- Primary key constraints uniquely identify records.
- Foreign key constraints enforce relationships between entities.
- Check constraints enforce rules such as non-negative balances, positive amounts, and valid difficulty values.
- Unique constraints are used for `block_id`.

### 12. Set Operations

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)

How it is used:

- `UNION` is used to combine account actors and miner actors.
- Membership-based queries using `IN` and `NOT IN` represent intersection-style and difference-style set logic.

### 13. Subqueries

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)

How it is used:

- Subqueries are used to find accounts above average balance.
- Subqueries are also used to find transactions associated with qualifying blocks.

### 14. Joins

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- Inner joins connect blocks, miners, and accounts.
- Left joins are used to retain transaction rows when sender accounts may be null.
- View definitions also use joins to create summarized virtual tables.

### 15. Views

Used in:

- [sql/queries.sql](/home/ayushch/Desktop/SQLChain/sql/queries.sql)
- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `miner_block_summary` summarizes mined blocks and total rewards.
- `account_transaction_summary` summarizes account balances and transaction participation.
- Views help present derived data without duplicating base tables.

### 16. PL/SQL / Procedural SQL

Used in:

- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- Since this project uses MySQL, the procedural part is implemented with MySQL stored procedures and functions rather than Oracle PL/SQL.
- Procedural constructs such as variables, handlers, conditional logic, loops, and transactions are used there.

### 17. Procedures

Used in:

- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `sp_transfer_amount` performs a validated account-to-account transfer.
- `sp_refresh_miner_counts` recalculates block counts for miners using a cursor.

### 18. Functions

Used in:

- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `fn_total_transactions_for_block` returns the number of transactions inside a specific block.
- This demonstrates reusable server-side computation.

### 19. Cursors

Used in:

- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `sp_refresh_miner_counts` declares a cursor over all miners.
- The procedure fetches one miner at a time and updates `total_blocks_mined`.

### 20. Triggers

Used in:

- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `trg_after_block_insert` fires after a block is inserted.
- It increments the miner's block count and credits the miner reward to the linked account automatically.

### 21. Exception Handling

Used in:

- [sql/stored_programs.sql](/home/ayushch/Desktop/SQLChain/sql/stored_programs.sql)

How it is used:

- `sp_transfer_amount` uses an `EXIT HANDLER FOR SQLEXCEPTION`.
- It rolls back the current transaction if an error occurs.
- `SIGNAL SQLSTATE '45000'` is used for custom validation failures such as insufficient balance.

### 22. Normalization

Used in:

- [docs/dbms_project.md](/home/ayushch/Desktop/SQLChain/docs/dbms_project.md)
- [sql/schema.sql](/home/ayushch/Desktop/SQLChain/sql/schema.sql)

How it is used:

- 1NF is achieved by storing atomic attributes only.
- 2NF is achieved by ensuring non-key attributes depend on the full key.
- 3NF is achieved by removing transitive dependencies across entities.
- 4NF is addressed by separating independent multivalued relationships such as blocks and transactions.
- 5NF is discussed in terms of decomposing the schema into joinable relations without redundant join dependencies.

## How the Go Code Uses the Database Design

The Go code is intentionally minimal, but it still uses the database concepts directly:

- [main.go](/home/ayushch/Desktop/SQLChain/main.go)
  - Reads database connection flags from the command line
  - Connects to MySQL using the database helper package
  - Detects whether this is a new chain
  - Calls schema initialization when the database is empty

- [database/database.go](/home/ayushch/Desktop/SQLChain/database/database.go)
  - Creates the database if it does not exist
  - Opens the MySQL connection
  - Reads table names from `INFORMATION_SCHEMA`
  - Creates tables by executing SQL statements
  - Supports schema bootstrap through reusable helper methods

- [blockchain/blockchain.go](/home/ayushch/Desktop/SQLChain/blockchain/blockchain.go)
  - Checks whether the required blockchain tables already exist
  - Removes unrelated tables during initial validation
  - Builds the relational schema for `accounts`, `miners`, `blocks`, and `transactions`
  - Encodes key constraints and relationships directly in the runtime DDL used by the app

- [wallet/wallet.go](/home/ayushch/Desktop/SQLChain/wallet/wallet.go)
  - Contains a minimal wallet-address helper
  - Keeps the project compilable while the main DBMS logic remains centered on SQL and schema design

## Setup

### 1. Requirements

- Go installed
- MySQL server running
- A MySQL user with permission to create and use databases

### 2. Install dependencies

```bash
go mod tidy
```

### 3. Run the application

```bash
go run . -pass YOUR_MYSQL_PASSWORD
```

Optional flags:

- `-ip` for database host
- `-port` for database port
- `-db` for database name
- `-user` for database username
- `-pass` for database password

Example:

```bash
go run . -ip 127.0.0.1 -port 3306 -db sqlchain -user root -pass rootpassword
```

## Running the SQL Files

After starting MySQL, you can execute the SQL scripts manually:

```sql
SOURCE sql/schema.sql;
SOURCE sql/sample_data.sql;
SOURCE sql/queries.sql;
SOURCE sql/stored_programs.sql;
```

Or run them from the MySQL client after switching into the project directory.

## Notes on Stored Programs

The application uses MySQL, so the procedural SQL section is implemented with MySQL stored procedures, functions, cursors, triggers, and handlers. If your college expects Oracle-specific PL/SQL syntax, the logic can be adapted, but this repository currently targets MySQL.

## Verification

The Go code builds successfully:

```bash
GOCACHE=/tmp/go-build go build ./...
GOCACHE=/tmp/go-build go test ./...
```

## Future Improvements

- Add proper wallet generation and signing
- Add transaction validation rules in Go
- Add genesis block creation
- Add a CLI for submitting transactions
- Add test cases for database initialization and query behavior

## Author

Ayush Choudhary
