#!/bin/bash
set -e

echo "Installing kubectl..."

sudo apt update
sudo apt install -y curl

ARCH=$(dpkg --print-architecture)

curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/${ARCH}/kubectl"

sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

rm -f kubectl

echo "Verifying kubectl..."
kubectl version --client

echo "kubectl installation completed!"
