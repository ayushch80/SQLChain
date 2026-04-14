package wallet

import (
	"crypto/sha256"
	"encoding/hex"
)

func generateWalletAddress(privateKey []byte) string {
	if len(privateKey) != 64 {
		return ""
	}

	hash := sha256.Sum256(privateKey)
	return hex.EncodeToString(hash[:16])
}
