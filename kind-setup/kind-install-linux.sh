#!/usr/bin/env bash
set -e

CLUSTER_NAME="dev"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"



echo "===================================================="
echo " Installing Kind"
echo "===================================================="

if ! command -v kind &> /dev/null; then
  curl -Lo kind https://kind.sigs.k8s.io/dl/v0.23.0/kind-linux-amd64
  chmod +x kind
  sudo mv kind /usr/local/bin/
else
  echo "Kind already installed"
fi

echo "===================================================="
echo " Creating Kind Kubernetes cluster: ${CLUSTER_NAME}"
echo "===================================================="

if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
  echo "Kind cluster already exists"
else
  kind create cluster \
    --name "${CLUSTER_NAME}" \
    --config "${SCRIPT_DIR}/kind-config.yaml"
fi

echo "===================================================="
echo " Kind Kubernetes cluster '${CLUSTER_NAME}' is READY ✅"
echo "===================================================="

kubectl cluster-info
kubectl get nodes
