SHELL := bash
.SHELLFLAGS := -euo pipefail -c

include versions.env
export KIND_VERSION KIND_CLUSTER_NAME KIND_NODE_IMAGE METALLB_CHART_VERSION INGRESS_NGINX_CHART_VERSION METRICS_SERVER_CHART_VERSION KUBE_PROMETHEUS_CHART_VERSION KUBECONFORM_VERSION

.PHONY: validate ansible-lint ansible-syntax yaml-lint shell-lint k8s-core k8s-obs k8s-down tools

validate: ansible-syntax yaml-lint shell-lint

ansible-syntax:
	@for playbook in ansible/*/playbook.yml; do \
		echo "syntax-check $$playbook"; \
		ansible-playbook --syntax-check -i ansible/inventories/example.ini "$$playbook"; \
	done

ansible-lint:
	ansible-lint ansible/

yaml-lint:
	yamllint -c .yamllint ansible kubernetes/kind kubernetes/platform kubernetes/scripts

shell-lint:
	@for script in $$(find kubernetes -name '*.sh' | sort); do \
		bash -n "$$script" || exit 1; \
	done
	shellcheck kubernetes/scripts/*.sh

k8s-core:
	bash kubernetes/scripts/kind-up.sh

k8s-obs: k8s-core
	helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
	helm repo update prometheus-community
	helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
		--namespace monitoring --create-namespace \
		--version "$${KUBE_PROMETHEUS_CHART_VERSION}" \
		--values kubernetes/observability/kube-prometheus-stack/values.yaml

k8s-down:
	bash kubernetes/scripts/kind-down.sh

tools:
	bash kubernetes/scripts/install-tools.sh
