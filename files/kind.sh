#!/bin/bash
set -e

echo "Installing kind..."

sudo apt update
sudo apt install -y curl

ARCH=$(uname -m)

if [ "$ARCH" = "x86_64" ]; then
    KIND_ARCH="amd64"
elif [ "$ARCH" = "aarch64" ]; then
    KIND_ARCH="arm64"
else
    echo "Unsupported architecture: $ARCH"
    exit 1
fi

curl -Lo ./kind "https://kind.sigs.k8s.io/dl/v0.33.0/kind-linux-${KIND_ARCH}"

chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind

echo "Verifying kind..."
kind version

echo "kind installation completed!"
