#!/bin/bash
set -e

echo "Step 1: Installing Docker"
./script/install-docker.sh

echo "Step 2: Installing kubectl"
./script/install-kubectl.sh

echo "Step 3: Installing kind"
./script/install-kind.sh

echo "Step 4: Installing Helm"
./script/install-helm.sh

echo "Step 5: Verifying tools"
./script/validate.sh

