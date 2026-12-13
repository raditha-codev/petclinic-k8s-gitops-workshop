# Spring PetClinic Microservices — Project Guide

This document describes the Spring PetClinic Microservices application, repository structure, and how to build, validate, and run the current setup. For the modernization engagement brief and objectives, see [`README.md`](README.md).

---

## 1. Overview

Spring PetClinic Microservices is a distributed microservices version of the Spring PetClinic sample application, built with **Java 17**, **Spring Boot 4**, and **Spring Cloud**. It models a veterinary clinic platform for managing pet owners, pets, visit histories, veterinarians, and an AI-assisted clinic chatbot, accompanied by infrastructure services for centralized configuration, service discovery, API routing, admin monitoring, distributed tracing, and metrics dashboards.

An architecture diagram is available in [`docs/microservices-architecture-diagram.jpg`](docs/microservices-architecture-diagram.jpg).

---

## 2. Services & Components

The stack consists of 11 components (8 Spring Boot applications and 3 observability services):

| Component | Default Port | Role |
|---|---|---|
| `config-server` | `8888` | Spring Cloud Config Server providing centralized configuration |
| `discovery-server` | `8761` | Netflix Eureka service registry |
| `api-gateway` | `8080` | Spring Cloud Gateway and AngularJS web UI |
| `customers-service` | `8081` | Pet owners and pets REST API |
| `visits-service` | `8082` | Pet visit history REST API |
| `vets-service` | `8083` | Veterinarians and specialties REST API |
| `genai-service` | `8084` | Spring AI chatbot microservice |
| `admin-server` | `9090` | Spring Boot Admin UI |
| `tracing-server` | `9411` | Zipkin distributed tracing server |
| `prometheus-server` | `9090` | Prometheus metrics scraper (`9091` in Docker Compose) |
| `grafana-server` | `3000` | Grafana metrics dashboards (`3030` in Docker Compose) |

---

## 3. Repository Structure

```text
.
├── spring-petclinic-config-server/      # Spring Cloud Config Server
├── spring-petclinic-discovery-server/   # Netflix Eureka Discovery Server
├── spring-petclinic-api-gateway/        # Spring Cloud Gateway + AngularJS UI
├── spring-petclinic-customers-service/  # Customers & Pets microservice
├── spring-petclinic-visits-service/     # Visits microservice
├── spring-petclinic-vets-service/       # Vets microservice
├── spring-petclinic-genai-service/      # Spring AI GenAI microservice
├── spring-petclinic-admin-server/       # Spring Boot Admin Server
├── helm/
│   ├── README.md                        # Helm chart overview and usage
│   └── spring-petclinic/                # Kubernetes Helm chart for all 11 components
├── k8s/
│   └── namespace.yaml                   # Kubernetes namespace manifest
├── scripts/
│   ├── deploy-k8s.sh                    # Current Kubernetes deployment script
│   ├── run_all.sh                       # Local multi-service startup script
│   ├── tagImages.sh                     # Container image tagging helper
│   ├── pushImages.sh                    # Container image push helper
│   └── chaos/                           # Chaos Monkey helper scripts
├── docker/                              # Prometheus & Grafana container configs
├── docker-compose.yml                   # Local Docker Compose stack
├── docs/                                # Architecture diagram & screenshots
├── pom.xml                              # Parent Maven POM
└── mvnw / mvnw.cmd                      # Maven wrapper
```

---

## 4. Building & Running Locally

### Maven Build

Build and run unit tests across all Java modules using the included Maven wrapper (requires Java 17):

```bash
./mvnw clean package
```

### Docker Compose

Run the full 11-component stack locally with Docker Compose:

```bash
docker compose up
```

Once started, local endpoints are available at:
- **PetClinic UI (API Gateway):** `http://localhost:8080`
- **Eureka Discovery Server:** `http://localhost:8761`
- **Spring Boot Admin:** `http://localhost:9090`
- **Zipkin Tracing:** `http://localhost:9411`
- **Grafana:** `http://localhost:3030`
- **Prometheus:** `http://localhost:9091`

---

## 5. Kubernetes Manifests & Helm Chart

Kubernetes deployment resources live under [`helm/spring-petclinic/`](helm/spring-petclinic/) and [`k8s/`](k8s/). See [`helm/README.md`](helm/README.md) for chart-specific details.

### Lint & Validate Manifests

```bash
# Lint the Helm chart
helm lint ./helm/spring-petclinic

# Render chart manifests and validate against Kubernetes JSON schemas
helm template petclinic ./helm/spring-petclinic -n petclinic \
  | kubeconform -strict -summary

# Validate the standalone namespace manifest
kubeconform -strict -summary ./k8s/namespace.yaml
```

### Current Deployment Script

The repository currently includes a deployment helper script:

```bash
./scripts/deploy-k8s.sh
```

It applies `k8s/namespace.yaml` and runs `helm upgrade --install` against `./helm/spring-petclinic` (supporting `NAMESPACE`, `RELEASE`, and `OPENAI_API_KEY` environment variables).
