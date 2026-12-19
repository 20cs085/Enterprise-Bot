
#!/bin/bash
set -e

echo "Installing Docker..."

sudo apt update
sudo apt install -y docker.io

echo "Starting Docker service..."
sudo service docker start

echo "Checking Docker version..."
docker --version

echo "Running Docker hello-world test..."
sudo docker run hello-world

echo "Docker installation and verification completed!"
