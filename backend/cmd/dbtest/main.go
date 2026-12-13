package main

import (
	"context"
	"fmt"
	"log"
	"time"

	"github.com/joho/godotenv"

	"github.com/ghosecorp/ghose-cloud/backend/internal/database"
)

func main() {

	if err := godotenv.Load(); err != nil {
		log.Fatal("Database configuration error: ", err)
	}

	cfg, err := database.LoadConfig()

	ctx, cancel := context.WithTimeout(
		context.Background(),
		10*time.Second,
	)

	defer cancel()

	pool, err := database.NewPostgresPool(ctx, cfg)

	if err != nil {
		log.Fatal("Database connection failed: ", err)
	}

	defer pool.Close()

	fmt.Println("Successfully connected to PostgreSQL!")
}
