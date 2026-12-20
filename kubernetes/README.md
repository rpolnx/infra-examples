# Kubernetes lab

Local labs run on Kind. Versions are pinned in `../versions.env`.

## Core profile

```sh
make k8s-core
kubectl get pods -A
make k8s-down
```

Installs Kind, MetalLB, ingress-nginx, and metrics-server. This is the only profile exercised by CI smoke.

## Observability

```sh
make k8s-obs
```

Installs `kube-prometheus-stack` from `observability/kube-prometheus-stack/values.yaml`; Grafana and Prometheus example values are in sibling folders.

## Data

| Folder | Notes |
|---|---|
| `data/redis` | Bitnami Redis chart wrapper + values |
| `data/rabbitmq` | chart values + runbook |
| `data/minio` | cert-manager gateway/virtual service examples |
| `data/mongo-replica-set` | MongoDB replica set values |
| `data/mongo-sharded` | MongoDB sharded chart values |

Stateful examples create PVCs. Remove the Kind cluster when done.

## Apps

| Folder | Notes |
|---|---|
| `apps/argo` | Argo Workflows gateway, cert, examples |
| `apps/gitlab` | GitLab chart values + gateway examples |
| `apps/go-cd` | GoCD chart values + gateway examples |
| `apps/sonar-qube` | SonarQube gateway examples |
| `apps/istio` | Istio gateway and monitoring examples |

These are heavy and intentionally not installed by `make k8s-core`.

## Platform certs

`platform/cert-manager` contains gateway/certificate examples and a README for local root CA generation. Generated keys and certificates are gitignored.

## Kafka

`kafka/plaintext` and `kafka/sasl_ssl` keep the original runbooks, values, and certificate helper scripts. Scripts under `kafka/*.sh` expect `BASE_CERT_PATH`, `NS`, `root_cert`, `root_key`, `keystore_password`, and `truststore_password` in the environment.

## Cleanup

```sh
make k8s-down
```

Deletes the `infra-examples` Kind cluster.
