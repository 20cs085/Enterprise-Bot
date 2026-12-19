echo "=====DOCKER======"
docker --version

echo "=====KUBECTL====="
kubectl --version --client

echo "======KIND======"
kind version 

echo "=====HELM======="
helm version

echo "====DOCKER STATUS ====="
systemctl is-active docker
