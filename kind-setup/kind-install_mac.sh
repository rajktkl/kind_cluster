#!/usr/bin/env bash
set -e

CLUSTER_NAME="dev"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "===================================================="
echo "Installing Kind & kubectl"
echo "===================================================="

if ! command -v kind &> /dev/null; then
  brew install kind
else
  echo "Kind already installed"
fi

if ! command -v kubectl &> /dev/null; then
  brew install kubectl
else
  echo "kubectl already installed"
fi

echo "===================================================="
echo "Creating Kind cluster: $CLUSTER_NAME"
echo "===================================================="

if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
  echo "Cluster already exists"
else
  kind create cluster \
    --name "${CLUSTER_NAME}" \
    --config "${SCRIPT_DIR}/kind-config.yaml"
fi

kubectl cluster-info

echo "===================================================="
echo "Installing ingress-nginx (Kind official)"
echo "===================================================="

kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s

echo "===================================================="
echo "Labeling worker nodes"
echo "===================================================="

kubectl get nodes --no-headers | awk '{print $1}' | grep worker | while read node; do
  kubectl label node "$node" ingress-ready=true --overwrite
done

echo "===================================================="
echo "Kind cluster is READY 🚀"
echo "===================================================="
