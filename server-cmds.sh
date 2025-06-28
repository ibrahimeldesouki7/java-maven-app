#!/bin/bash

# Write dynamic IMAGE value to .env
# Update IMAGE in the existing .env file
sed -i "s/^IMAGE=.*/IMAGE=$1/" .env || echo "IMAGE=$1" >> .env

# Start services using docker compose
docker compose -f docker-compose.yaml up -d

echo "Deployment completed successfully"
