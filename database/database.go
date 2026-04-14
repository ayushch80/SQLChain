package database

import (
	"database/sql"
	"fmt"
	"strings"

	"github.com/go-sql-driver/mysql"
)

func GetDatabase(ip, port, username, password, dbName string) (*sql.DB, error) {
	var db *sql.DB

	cfg := mysql.NewConfig()
	cfg.User = username
	cfg.Passwd = password
	cfg.Net = "tcp"
	cfg.Addr = ip + ":" + port

	var err error
	db, err = sql.Open("mysql", cfg.FormatDSN())
	if err != nil {
		return nil, err
	}
	defer db.Close()

	pingErr := db.Ping()
	if pingErr != nil {
		return nil, pingErr
	}

	createDBQuery := fmt.Sprintf("CREATE DATABASE IF NOT EXISTS %s", dbName)
	_, err = db.Exec(createDBQuery)
	if err != nil {
		return nil, err
	}
	db.Close()

	cfg.DBName = dbName

	db, err = sql.Open("mysql", cfg.FormatDSN())
	if err != nil {
		return nil, err
	}

	pingErr = db.Ping()
	if pingErr != nil {
		return nil, pingErr
	}

	return db, nil
}

func GetTableNames(db *sql.DB, dbName string) ([]string, error) {
	var tables []string

	query := fmt.Sprintf("SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE' AND TABLE_SCHEMA = '%s'", dbName)
	rows, err := db.Query(query)
	if err != nil {
		return tables, err
	}
	defer rows.Close()

	for rows.Next() {
		var tableName string
		if err := rows.Scan(&tableName); err != nil {
			return tables, err
		}
		tables = append(tables, tableName)
	}

	return tables, nil
}

func DeleteTable(db *sql.DB, tableName string) error {
	query := fmt.Sprintf("DROP TABLE %s", tableName)
	_, err := db.Exec(query)
	if err != nil {
		return err
	}

	return nil
}

func GetTableSchema(db *sql.DB, tableName string) ([][]string, error) {
	var schema [][]string

	query := fmt.Sprintf("SELECT column_name, data_type FROM INFORMATION_SCHEMA.COLUMNS WHERE table_name = '%s'", tableName)
	res, err := db.Query(query)
	if err != nil {
		return schema, err
	}

	for res.Next() {
		var (
			col   string
			dtype string
		)

		if err := res.Scan(&col, &dtype); err != nil {
			return schema, err
		}

		// skip unwanted cols
		switch col {
		case "USER", "HOST", "CURRENT_CONNECTIONS", "TOTAL_CONNECTIONS":
			continue
		}

		schema = append(schema, []string{col, dtype})
	}

	return schema, nil
}

func ExecStatements(db *sql.DB, statements []string) error {
	for _, stmt := range statements {
		if _, err := db.Exec(stmt); err != nil {
			return err
		}
	}

	return nil
}

func CreateTable(db *sql.DB, tableName string, schema [][]string) error {
	var schemaString string

	for i := range schema {
		schemaString += strings.Join(schema[i], " ")
		if i != len(schema)-1 {
			schemaString += ", "
		}
	}

	query := fmt.Sprintf("CREATE TABLE %s (%s)", tableName, schemaString)
	fmt.Println(query)
	_, err := db.Exec(query)
	if err != nil {
		return err
	}

	return err
}
