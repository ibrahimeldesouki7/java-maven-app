# Write dynamic IMAGE value to .env
# we use Temporary .image.env file for that image App only. we don't use .env file,
# because we use it already for postgres image environment variables "POSTGRES_PASSWORD", so if we execute (rm .env), the postgres image won't run

echo "IMAGE=$1" > .image.env

# Start services using docker compose

docker compose --env-file .image.env -f docker-compose.yaml up -d

# Optional: Add a short wait or log check here if needed

sleep 5

# Remove the .image.env file after use

rm .image.env

echo "Deployment completed successfully"