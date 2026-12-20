#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "${ROOT_DIR}/versions.env"

require() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "missing dependency: $1" >&2
    exit 1
  fi
}

require docker
require kind
require kubectl
require helm

clusters="$(kind get clusters)"
if ! grep -qx "${KIND_CLUSTER_NAME}" <<< "${clusters}"; then
  kind create cluster \
    --name "${KIND_CLUSTER_NAME}" \
    --config "${ROOT_DIR}/kubernetes/kind/cluster-kind.yml" \
    --wait 120s
fi

helm repo add --force-update metallb https://metallb.github.io/metallb
helm repo add --force-update ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo add --force-update metrics-server https://kubernetes-sigs.github.io/metrics-server
helm repo update metallb ingress-nginx metrics-server

helm upgrade --install metallb metallb/metallb \
  --namespace metallb-system --create-namespace \
  --version "${METALLB_CHART_VERSION}" \
  --wait --timeout 120s

kind_network_subnet="$(docker network inspect kind --format '{{range .IPAM.Config}}{{.Subnet}} {{end}}' | tr ' ' '\n' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/' | head -1)"
base_ip="${kind_network_subnet%%/*}"
pool_prefix="${base_ip%.*}"
metallb_range="${pool_prefix}.200-${pool_prefix}.255"

sed "s#__METALLB_RANGE__#${metallb_range}#" \
  "${ROOT_DIR}/kubernetes/platform/metallb-configmap.yaml" | kubectl apply -f -

helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --version "${INGRESS_NGINX_CHART_VERSION}" \
  --values "${ROOT_DIR}/kubernetes/platform/ingress-nginx/values.yaml" \
  --wait --timeout 180s

helm upgrade --install metrics-server metrics-server/metrics-server \
  --namespace kube-system \
  --version "${METRICS_SERVER_CHART_VERSION}" \
  --values "${ROOT_DIR}/kubernetes/platform/metrics-server/values.yaml" \
  --wait --timeout 120s

kubectl wait --for=condition=Available deployment/metrics-server -n kube-system --timeout=120s
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=180s
kubectl rollout status deployment/metallb-controller -n metallb-system --timeout=120s
kubectl get nodes
kubectl get pods -A
