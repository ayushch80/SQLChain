package main

import (
	"flag"
	"fmt"

	"github.com/ayushch80/SQLChain/blockchain"
	"github.com/ayushch80/SQLChain/database"
)

func main() {

	dbIP := flag.String("ip", "0.0.0.0", "Database IP")
	dbPort := flag.String("port", "3306", "Database port")

	dbName := flag.String("db", "sqlchain", "Database name")

	dbUser := flag.String("user", "root", "Database user")
	dbPass := flag.String("pass", "", "Database password")

	// isNewChain := flag.Boolean("new", false, "Is new blockchain?")

	flag.Parse()

	if *dbPass == "" {
		err := fmt.Errorf("ERROR: Please provide database password")
		fmt.Println(err)
		return
	}

	db, err := database.GetDatabase(*dbIP, *dbPort, *dbUser, *dbPass, *dbName)
	if err != nil {
		fmt.Println(err)
		return
	}

	isNewChain, err := blockchain.IsNewChain(db, *dbName)
	if err != nil {
		fmt.Println(err)
		return
	}

	if isNewChain {
		// setup the tables
		err := blockchain.InitDB(db)
		if err != nil {
			fmt.Println(err)
			return
		}

		// mine the genesis block

		// return
	}

	// continue normally
	fmt.Println(isNewChain)

	defer db.Close()
}
