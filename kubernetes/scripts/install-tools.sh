#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "${ROOT_DIR}/versions.env"

bin_dir="${BIN_DIR:-$HOME/.local/bin}"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT

mkdir -p "${bin_dir}"
arch="$(uname -m)"
case "${arch}" in
  x86_64) kind_arch="amd64"; kubeconform_arch="amd64" ;;
  aarch64|arm64) kind_arch="arm64"; kubeconform_arch="arm64" ;;
  *) echo "unsupported architecture: ${arch}" >&2; exit 1 ;;
esac

curl -fsSL "https://kind.sigs.k8s.io/dl/v${KIND_VERSION}/kind-linux-${kind_arch}" \
  -o "${tmp_dir}/kind"
install -m 0755 "${tmp_dir}/kind" "${bin_dir}/kind"

curl -fsSL "https://github.com/yannh/kubeconform/releases/download/v${KUBECONFORM_VERSION}/kubeconform-linux-${kubeconform_arch}.tar.gz" \
  -o "${tmp_dir}/kubeconform.tar.gz"
tar -xzf "${tmp_dir}/kubeconform.tar.gz" -C "${tmp_dir}" kubeconform
install -m 0755 "${tmp_dir}/kubeconform" "${bin_dir}/kubeconform"
