
#!/bin/bash
set -e

echo "Installing Helm..."

sudo apt-get update
sudo apt-get install -y curl

curl -fsSL -o get_helm.sh \
https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4

chmod 700 get_helm.sh
./get_helm.sh

rm -f get_helm.sh

echo "Verifying Helm..."
helm version

echo "Helm installation completed!"
