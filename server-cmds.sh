#!/usr/bin/env bash

# old commands
#export IMAGE=$1
#export DOCKER_USER=$2
#export DOCKER_PWD=$3
#echo $DOCKER_PWD | docker login -u $DOCKER_USER --password-stdin
#docker-compose -f docker-compose.yaml up --detach
#echo "success"

# another old commands
# Load .env file
#set -a
#source .env
#set +a
#
#echo $DOCKER_PWD | docker login -u $DOCKER_USER --password-stdin
#docker-compose -f docker-compose.yaml up --detach
#echo "success"


# Hint: if we wanna use (amazon-ecr-credential-helper) instead of using docker login.
#set -e
#
## Update packages and install Docker if not installed
#sudo yum update -y
#sudo yum install -y docker amazon-ecr-credential-helper
#sudo systemctl enable docker
#sudo systemctl start docker
#
## Configure Docker to use ECR credential helper
#mkdir -p ~/.docker
#cat <<EOF > ~/.docker/config.json
#{
#  "credHelpers": {
#    "<your_aws_account_id>.dkr.ecr.<your_region>.amazonaws.com": "ecr-login"
#  }
#}
#EOF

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
