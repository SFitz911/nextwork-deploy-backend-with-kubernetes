#!/usr/bin/env bash
# Create the local kind cluster if it doesn't exist yet.
set -euo pipefail
if ! kind get clusters 2>/dev/null | grep -qx nextwork-eks-cluster; then
  kind create cluster --config kind-cluster.yaml --wait 180s
fi
kind export kubeconfig --name nextwork-eks-cluster >/dev/null
kubectl wait --for=condition=Ready nodes --all --timeout=180s >/dev/null
