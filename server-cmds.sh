#!/usr/bin/env bash

#export IMAGE=$1
#export DOCKER_USER=$2
#export DOCKER_PWD=$3
#echo $DOCKER_PWD | docker login -u $DOCKER_USER --password-stdin
#docker-compose -f docker-compose.yaml up --detach
#echo "success"


#!/bin/bash
set -euo pipefail

# Load .env variables
set -a
source .env
set +a

echo "Logging in to Docker Hub..."
echo "$DOCKER_PWD" | docker login -u "$DOCKER_USER" --password-stdin

echo "Deploying containers with docker-compose..."
docker-compose --env-file .env -f docker-compose.yaml up -d

echo "Deployment complete!"

# Cleanup sensitive file
shred -u .env 2>/dev/null || rm -f .env
echo ".env removed for security."
