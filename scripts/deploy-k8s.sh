#!/usr/bin/env bash
set -euo pipefail

# Deploy spring-petclinic to Kubernetes.

NAMESPACE="${NAMESPACE:-petclinic}"
RELEASE="${RELEASE:-petclinic}"
OPENAI_API_KEY="${OPENAI_API_KEY:-demo}"

echo "Applying namespace manifest..."
kubectl apply -f k8s/namespace.yaml

echo "Running helm upgrade --install..."
helm upgrade --install "${RELEASE}" ./helm/spring-petclinic \
  --namespace "${NAMESPACE}" \
  --set "genaiSecrets.openaiApiKey=${OPENAI_API_KEY}"

echo "Done. Check pods manually with: kubectl get pods -n ${NAMESPACE}"
