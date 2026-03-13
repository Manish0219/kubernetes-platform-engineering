# Deployment Guide

## Purpose

This guide explains how the platform is intended to be deployed and validated from infrastructure provisioning through workload delivery.

It is written to be understandable by:

- recruiters who want to see end-to-end ownership
- interviewers who want to probe technical choices
- engineers who want to understand the expected operator workflow

## Deployment Model

The platform uses a staged deployment model:

1. Bootstrap Terraform remote state
2. Provision AWS infrastructure with Terraform
3. Bootstrap Argo CD into the cluster
4. Let Argo CD deploy platform services
5. Let Argo CD deploy workload applications
6. Validate health, metrics, and sync status

This design keeps infrastructure provisioning separate from application deployment while still supporting continuous delivery.

## Prerequisites

Before deployment, the following should exist:

- an AWS account with appropriate permissions
- a GitHub repository for this codebase
- an IAM role for GitHub Actions OIDC
- remote state configuration for Terraform
- a registered domain if `external-dns` and ingress are used
- a container registry target in ECR

## Step 1: Bootstrap Terraform State

The `terraform/bootstrap` stack creates:

- the S3 bucket for remote state
- the DynamoDB table for state locking
- the KMS key for encryption

This should be applied first because the environment stacks depend on it for remote state.

## Step 2: Provision Environment Infrastructure

Each environment stack under `terraform/environments/` provisions:

- networking
- EKS cluster
- node groups
- ECR repositories
- IRSA-compatible IAM roles
- baseline monitoring resources

Typical order:

1. `dev`
2. `stage`
3. `prod`

In interviews, this is a useful point to explain that promotion should be staged and boring, not dramatic.

## Step 3: Access The Cluster

Once EKS is provisioned, update local kubeconfig using the AWS CLI for the target environment cluster.

At this point you should verify:

- nodes are healthy
- core namespaces exist or can be created
- the control plane is reachable

## Step 4: Install Argo CD Bootstrap

Argo CD should be installed first, either manually or through a bootstrap process. After that, apply the root Argo CD application from:

`argocd/applications/bootstrap/root.yaml`

This makes Argo CD manage the repository content from Git rather than relying on manual `kubectl apply` for ongoing operations.

## Step 5: Argo CD Sync Order

The repository is designed with sync waves so deployment order is explicit.

### Wave 0

Platform base resources:

- namespaces
- quotas
- limit ranges
- network policies
- RBAC
- environment config maps

### Wave 1

Shared platform services:

- ingress-nginx
- cert-manager
- external-dns
- cluster-autoscaler
- kube-prometheus-stack

### Wave 2

Configuration that depends on installed controllers:

- cert-manager issuers
- monitoring rules and dashboards

### Wave 3

Application workloads:

- sample FastAPI microservice

This ordering is worth calling out in interviews because it shows dependency-aware deployment design.

## Step 6: Build And Publish The Application Image

The sample microservice is built from:

`app/sample-microservice/`

GitHub Actions handles:

- Docker build
- optional push to ECR
- tag generation

Before production use, replace placeholder image references in the Argo CD application manifests with the real ECR repository URLs created by Terraform.

## Step 7: Validate Deployment

After sync completes, validate:

- Argo CD application health
- pod readiness in `apps`, `monitoring`, `networking`, and `cert-manager`
- ingress availability
- metrics endpoint exposure
- sample app route and health endpoints

The sample app should respond on:

- `/`
- `/healthz`
- `/readyz`
- `/metrics`

## CI/CD Validation

The GitHub Actions workflows provide four quality gates:

### Terraform Validation

- formatting check
- `terraform init -backend=false`
- `terraform validate`

### Docker Build And Push

- container build validation on pull requests
- ECR push on approved branches or manual dispatch

### Helm Lint

- chart linting
- template rendering checks

### Deployment Validation

- Kustomize rendering
- Helm rendering
- Kubernetes manifest schema validation with `kubeconform`

This is a strong interview point because it demonstrates that delivery is guarded by automated feedback, not just good intentions.

## Production Readiness Notes

Before using this project in a real environment, the following should be completed:

- replace placeholder AWS account IDs
- replace placeholder GitHub repo URLs
- replace example domain names
- wire real secrets delivery
- scope IAM policies more tightly
- define backup and restore policies
- add rollout approval or promotion controls for production

## Best Way To Explain This In An Interview

Use this short narrative:

“Terraform provisions the AWS foundation. Argo CD continuously reconciles the cluster from Git. Helm packages the application. GitHub Actions validates infrastructure, container, and manifest changes. The sample FastAPI app proves the platform can actually onboard and run a service end to end.”

That answer is concise, complete, and technically credible.
