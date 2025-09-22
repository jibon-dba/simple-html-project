#!/bin/bash

# Deployment script for Ubuntu VM
set -e

echo "Starting deployment on Ubuntu VM..."

# Variables
IMAGE_NAME="simple-html-app"
CONTAINER_NAME="simple-html-app"
PORT=8080

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed. Installing Docker..."
    sudo apt-get update
    sudo apt-get install -y docker.io
    sudo systemctl enable docker
    sudo systemctl start docker
    sudo usermod -aG docker $USER
    echo "Docker installed successfully."
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "Docker Compose is not installed. Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo "Docker Compose installed successfully."
fi

# Build the Docker image
echo "Building Docker image..."
docker-compose build

# Stop and remove existing container if it exists
if [ "$(docker ps -aq -f name=$CONTAINER_NAME)" ]; then
    echo "Stopping and removing existing container..."
    docker stop $CONTAINER_NAME || true
    docker rm $CONTAINER_NAME || true
fi

# Run the new container
echo "Starting new container..."
docker-compose up -d

# Wait for the container to start
sleep 5

# Check if the container is running
if [ "$(docker ps -q -f name=$CONTAINER_NAME)" ]; then
    echo "Deployment successful! Container is running."
    echo "Application is available at: http://localhost:$PORT"
else
    echo "Deployment failed! Container is not running."
    exit 1
fi

# Clean up unused images
echo "Cleaning up unused Docker images..."
docker image prune -af

echo "Deployment script completed."
