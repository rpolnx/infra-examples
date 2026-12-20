# infra-examples

Small DevOps reference catalog: Ansible playbooks and a local Kind/Kubernetes lab, reorganized from earlier study repositories.

## Tracks

- [`ansible/`](ansible/README.md) — basics, docker install, docker deploy, mount disk, users + SSH keys.
- [`kubernetes/`](kubernetes/README.md) — Kind cluster, platform addons, observability, data services, app tooling, Kafka examples.

## Quickstart

```sh
make tools            # installs kind + kubeconform into ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
make k8s-core         # Kind + MetalLB + ingress-nginx + metrics-server
kubectl get pods -A
make k8s-down
```

Validate Ansible + shell + YAML:

```sh
ansible-galaxy collection install -r ansible/requirements.yml
make validate
```

Optional stricter Ansible rules:

```sh
make ansible-lint
```

## Ansible samples

| Folder | Purpose |
|---|---|
| `ansible/basics` | connectivity debug + ping |
| `ansible/docker-install` | Docker Engine + Compose plugin from Docker apt repo |
| `ansible/docker-deploy` | validate + deploy local Compose stack |
| `ansible/mount-disk` | partition, format ext4, mount, fstab |
| `ansible/user-ssh` | admin group, users, generated ed25519 keys, authorized keys |

Inventories use documentation-only addresses (`192.0.2.0/24`). Never commit real hosts, keys, or passwords.

## Kubernetes profiles

| Profile | Contents | Target |
|---|---|---|
| core | Kind, MetalLB, ingress-nginx, metrics-server | `make k8s-core` |
| observability | kube-prometheus-stack, Grafana, Prometheus values | `make k8s-obs` |
| data | Redis, RabbitMQ, MinIO, Mongo replica set/sharded | per-folder READMEs |
| apps | Argo, GitLab, GoCD, SonarQube, Istio gateways | per-folder READMEs |
| kafka | plaintext + SASL/SSL examples, Kafdrop chart | `kubernetes/kafka` |

All chart versions live in [`versions.env`](versions.env). Core profile is what CI smoke-tests.

## Layout

```text
ansible/                 playbook catalog + example inventories
kubernetes/kind/         Kind cluster config
kubernetes/platform/     MetalLB, ingress-nginx, metrics-server, cert-manager
kubernetes/observability/ kube-prometheus-stack, grafana, prometheus values
kubernetes/data/         redis, rabbitmq, minio, mongo examples
kubernetes/apps/         argo, gitlab, go-cd, sonarqube, istio
kubernetes/kafka/        plaintext + sasl_ssl examples and cert scripts
kubernetes/scripts/      kind-up, kind-down, install-tools
versions.env             pinned versions
Makefile                 validate, k8s-core, k8s-obs, k8s-down, tools
```

## Validation

- `ansible-playbook --syntax-check` for every playbook.
- `yamllint` for Ansible and Kubernetes YAML.
- `shellcheck` for `kubernetes/scripts`; `bash -n` for every shell script.
- CI also boots the core Kind profile, waits for healthy deployments, and tears it down.

## Related repositories

Application deployment (Terraform + Ansible for a single Go service) lives in `go-service-blueprint`.
