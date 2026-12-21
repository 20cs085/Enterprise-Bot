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

echo "Step 6: Creating Kubernetes cluster"
kind create cluster --name enterprise-bot-cluster

echo "Step 7: Building Docker image"
docker build -t enterprise-bot:1.0 ./service

echo "Step 8: Loading image into Kubernetes"
kind load docker-image enterprise-bot:1.0 --name enterprise-bot-cluster

echo "Step 9: Validate the Helm chart"
helm lint ./chart

echo "Step 10: Deploying application using Helm"
helm upgrade --install enterprise-bot ./chart

echo " Step Check Pods , deployment & services "
kubectl get pods 
kubectl get deployment
kubectl get services 

echo "Access application"
kubectl port-forward service/enterprise-bot 9091:80

echo "open another terminal & check the output"
curl http://localhost:9091

echo "Setup completed successfully!"
