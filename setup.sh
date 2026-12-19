#!/bin/bash
set -e

echo "Step 1: Installing Docker"
./files/docker.sh

echo "Step 2: Installing kubectl"
./files/kubectl.sh

echo "Step 3: Installing kind"
./files/kind.sh

echo "Step 4: Installing Helm"
./files/helm.sh

echo "Step 5: Verifying tools"
./files/verify.sh

