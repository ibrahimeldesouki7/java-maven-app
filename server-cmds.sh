# Write dynamic IMAGE value to .env

echo "IMAGE=$1" > .env

# Start services using docker compose

docker compose -f docker-compose.yaml up -d

# Optional: Add a short wait or log check here if needed

sleep 5

# Remove the .env file after use

rm -f .env

echo "Deployment completed successfully"