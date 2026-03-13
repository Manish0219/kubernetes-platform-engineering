# Architecture Overview

## Executive Summary

This project models a modern Kubernetes platform repository for AWS EKS. It separates cloud provisioning, cluster configuration, deployment orchestration, application packaging, and runtime operations into clearly defined layers.

That separation is deliberate. Strong platform engineering work is not just about standing up infrastructure. It is about creating a system that is understandable, repeatable, secure, and operable by other teams.

## Architecture Goals

The architecture is optimized around five goals:

1. Reproducibility  
   All critical infrastructure and deployment state should be recreated from version-controlled definitions.

2. Separation of concerns  
   Terraform provisions infrastructure, Argo CD reconciles cluster state, Helm packages workloads, and GitHub Actions validates changes before they are promoted.

3. Environment consistency  
   `dev`, `stage`, and `prod` follow the same structure so promotion is about controlled differences, not reinvented stacks.

4. Operational readiness  
   Health checks, metrics, alert rules, namespace boundaries, and workload packaging are built into the platform shape.

5. Interview clarity  
   The repository should communicate engineering decisions quickly to a recruiter, hiring manager, or senior engineer.

## Logical Architecture

### Layer 1: Cloud Foundation

Terraform provisions the base AWS footprint:

- VPC and subnets
- internet and NAT routing
- EKS cluster
- managed node groups
- ECR repositories
- IAM roles for cluster services
- monitoring-related AWS resources such as CloudWatch log groups and SNS topics

This layer answers the question: where does the platform run?

### Layer 2: Cluster Foundation

Kubernetes base manifests establish a baseline control plane operating model:

- namespaces
- resource quotas
- limit ranges
- cluster RBAC
- baseline network policies
- ingress class

This layer answers the question: what are the default rules of the cluster?

### Layer 3: Platform Services

Argo CD deploys the shared operational services required by most Kubernetes platforms:

- ingress-nginx for north-south traffic
- cert-manager for certificate management
- external-dns for DNS automation
- cluster-autoscaler for node scaling
- kube-prometheus-stack for monitoring

This layer answers the question: what shared services make the platform usable?

### Layer 4: Workload Delivery

Applications are packaged as Helm charts and reconciled by Argo CD. The sample FastAPI microservice demonstrates:

- containerized app delivery
- readiness and liveness endpoints
- Prometheus metrics exposure
- environment-specific values via Helm

This layer answers the question: how do teams deploy applications onto the platform?

## Physical Repository Architecture

```text
terraform/
  bootstrap/
  environments/
  modules/

kubernetes/
  base/
  environments/
  ingress/
  cert-manager/
  external-dns/
  autoscaler/
  monitoring/

argocd/
  projects/
  applications/

helm/
  sample-app/

app/
  sample-microservice/
```

This layout is important because it mirrors platform responsibilities rather than grouping files by tool only.

## Deployment Ordering

One of the strongest parts of the design is deployment ordering through GitOps.

The order is:

1. cluster base resources
2. platform components with CRDs and controllers
3. configuration that depends on those controllers
4. application workloads

This avoids a common platform mistake: applying everything at once and hoping dependencies resolve themselves.

## GitOps Design

Argo CD is the deployment control plane.

Why Argo CD fits this architecture:

- it keeps Git as the source of truth
- it continuously detects drift
- it makes environment promotion auditable
- it provides a clean mental model for platform teams and application teams

The repository uses Argo CD projects to separate platform-level concerns from workload-level concerns. That is a useful design choice in interviews because it demonstrates multi-team thinking and access boundary awareness.

## Environment Strategy

The project uses three environments:

- `dev` for fast iteration
- `stage` for integration confidence
- `prod` for stable, controlled delivery

Each environment follows the same structural pattern, but differs in:

- VPC CIDR ranges
- node sizing
- cluster scale
- DNS domains
- retention settings

This is the right kind of environment variation. The topology stays recognizable, while the operational profile changes appropriately.

## Security Architecture

Security is applied in layers:

- AWS IAM for infrastructure-level identity
- IRSA for service-level identity inside Kubernetes
- namespace boundaries for tenancy separation
- RBAC for access control
- resource quotas and policies for safer multi-team behavior
- CI validation before changes are merged

This is not a “security last” design. Security is built into the platform shape itself.

## Observability Architecture

The platform uses a Prometheus-oriented observability model:

- Prometheus for metrics
- Grafana for dashboards
- Alertmanager for alert routing
- app-level `/metrics` for workload visibility
- health endpoints for readiness and liveness

This demonstrates a key platform principle: if teams cannot observe the platform, they do not really own it.

## Key Tradeoffs

### Why AWS EKS instead of self-managed Kubernetes?

EKS reduces control-plane operational burden and is a pragmatic choice for most teams that want managed Kubernetes with strong AWS integration.

### Why Helm and Argo CD together?

Helm handles packaging and parameterization well. Argo CD handles reconciliation and deployment state well. They solve different problems and work well together.

### Why Terraform for infrastructure instead of pushing everything into Helm or Crossplane?

Terraform remains a strong choice for AWS resource provisioning, team familiarity, and modular infrastructure composition. It also keeps cloud provisioning clearly separated from cluster application state.

### Why keep a sample application in the repo?

Because a platform is only credible when it demonstrates how workloads actually land on it. The sample FastAPI service turns the repository from an infrastructure sketch into a real delivery platform example.

## What Interviewers Should Notice

- The repository is layered cleanly.
- The deployment flow is deterministic.
- The environment strategy is realistic.
- The platform services are not random; they support ingress, certificates, DNS, scaling, and monitoring.
- The sample app proves that the platform is usable, not theoretical.

## Closing View

The architecture is not designed to maximize novelty. It is designed to maximize correctness, maintainability, and explainability. That is what strong platform engineering usually looks like in real organizations.
