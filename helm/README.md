# Helm Chart: `spring-petclinic`

[`spring-petclinic/`](spring-petclinic) is the Helm chart for deploying the 11-component Spring PetClinic Microservices stack to Kubernetes. See [`PROJECT.md`](../PROJECT.md) for the full project guide and [`README.md`](../README.md) for the modernization engagement brief.

## Included Components

| Component | Kubernetes Service | Port |
|---|---|---|
| Config server | `config-server` | `8888` |
| Discovery server (Eureka) | `discovery-server` | `8761` |
| Customers service | `customers-service` | `8081` |
| Visits service | `visits-service` | `8082` |
| Vets service | `vets-service` | `8083` |
| GenAI service | `genai-service` | `8084` |
| API gateway (UI) | `api-gateway` | `8080` |
| Admin server | `admin-server` | `9090` |
| Tracing server (Zipkin) | `tracing-server` | `9411` |
| Prometheus | `prometheus-server` | `9090` |
| Grafana | `grafana-server` | `3000` |

## Usage

### Deploy via Script

```bash
./scripts/deploy-k8s.sh
```

Applies `k8s/namespace.yaml` and runs `helm upgrade --install` with `./helm/spring-petclinic`.

### Lint & Render

```bash
helm lint ./helm/spring-petclinic
helm template petclinic ./helm/spring-petclinic -n petclinic | kubeconform -strict -summary
kubeconform -strict -summary ./k8s/namespace.yaml
```
