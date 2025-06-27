# Write dynamic IMAGE value to .env

echo "IMAGE=$1" >> .env

# Start services using docker compose

docker compose -f docker-compose.yaml up -d

echo "Deployment completed successfully"