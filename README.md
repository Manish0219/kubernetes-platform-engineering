# Kubernetes Platform Engineering

A DevOps-focused, portfolio-grade repository demonstrating professional Git workflows, CI/CD integration, infrastructure versioning, and GitOps-based deployment practices for cloud-native applications.

This project shows how to design, provision, secure, deploy, and operate workloads on Kubernetes using Terraform, Argo CD, Helm, GitHub Actions, Docker, and FastAPI.

It is intentionally structured like a real platform repository rather than a tutorial repo. The goal is to show end-to-end platform thinking:

- infrastructure provisioning with Terraform
- cluster bootstrapping and GitOps with Argo CD
- workload packaging with Helm
- CI validation and image delivery with GitHub Actions
- observability and operational readiness with Prometheus-compatible metrics

For recruiters and interviewers, this project is meant to answer a simple question clearly:

Can this candidate design a maintainable internal platform and explain the tradeoffs?

The answer this repository aims to demonstrate is yes.

## What This Project Builds

The platform is designed around AWS and EKS, with environment separation for `dev`, `stage`, and `prod`.

At a high level, the repository provides:

- Terraform modules for VPC, EKS, ECR, IAM, and monitoring foundation
- Kubernetes base manifests for namespaces, quotas, RBAC, and network policies
- Argo CD applications for platform components and workloads
- A sample Helm chart for a microservice
- A sample FastAPI microservice with Docker packaging
- GitHub Actions workflows for validation, build, and deployment checks

## Why This Project Is Strong For Interviews

Many infrastructure portfolios stop at provisioning a cluster. This one goes further and demonstrates:

- separation of infrastructure concerns from application concerns
- GitOps as the source of truth for deployment state
- reusable Terraform modules instead of one large environment file
- opinionated namespace and policy structure
- practical CI checks for Terraform, Helm, Docker, and manifest validation
- production-aware concerns such as IRSA, metrics, readiness endpoints, and layered deployment ordering

It also gives interviewers multiple angles to discuss:

- platform architecture
- Kubernetes operations
- AWS design decisions
- CI/CD strategy
- security posture
- observability and troubleshooting

## Repository Structure

```text
.
├── .github/workflows/        # CI workflows
├── app/sample-microservice/  # FastAPI workload example
├── argocd/                   # Argo CD projects and applications
├── docs/                     # Interview-friendly documentation
├── helm/sample-app/          # Helm chart for the sample workload
├── kubernetes/               # Base manifests and environment overlays
└── terraform/                # AWS infrastructure and environment stacks
```

## Core Flows

### 1. Infrastructure Flow

Terraform provisions the AWS foundation:

- networking through VPC and subnets
- an EKS cluster per environment
- ECR repositories for container images
- IRSA-compatible IAM roles for platform services
- CloudWatch and SNS resources for baseline monitoring

### 2. GitOps Flow

Argo CD continuously reconciles Git to the cluster.

- cluster base resources are applied first
- platform services such as ingress, cert-manager, external-dns, autoscaler, and monitoring are layered next
- workload applications are deployed after platform dependencies are available

### 3. Application Delivery Flow

The sample FastAPI app is containerized and validated through GitHub Actions.

- Docker builds the image
- ECR stores the artifact
- Helm templates the deployment definition
- Argo CD syncs the desired state into the cluster

## Technologies Used

- AWS EKS
- Terraform
- Kubernetes
- Helm
- Argo CD
- GitHub Actions
- FastAPI
- Docker
- Prometheus-compatible metrics

## Documentation

- [Architecture](./docs/architecture.md)
- [Deployment Guide](./docs/deployment-guide.md)
- [Security](./docs/security.md)
- [Troubleshooting](./docs/troubleshooting.md)

## Recommended Demo Narrative

If you are presenting this project in an interview, the strongest walkthrough is:

1. Start with the architecture and explain the separation between infrastructure, GitOps, and workloads.
2. Show Terraform environment stacks and reusable modules.
3. Show Argo CD applications and explain deployment ordering with sync waves.
4. Show the FastAPI service and Helm chart to demonstrate application onboarding.
5. Show GitHub Actions to explain validation gates and image delivery.
6. Close with security and observability to show production thinking.

## What Is Intentionally Simplified

This project is designed to be readable in an interview setting, so a few things are intentionally simplified:

- placeholder repo URLs and AWS account IDs are used in some manifests
- secrets delivery is described, but not fully implemented with a secrets operator
- production rollout strategies such as canary analysis are not yet wired end to end
- cost controls and multi-account governance are shown conceptually, not fully operationalized

Those choices keep the project focused on platform design quality instead of hiding the core ideas under too much vendor-specific complexity.

## Next Logical Enhancements

- replace placeholder values with real environment-specific settings
- add External Secrets or Secrets Store CSI driver
- add policy-as-code with OPA Gatekeeper or Kyverno
- add Trivy, Checkov, and SAST workflows
- add progressive delivery with Argo Rollouts
- add full dashboard and alert catalogs per service

## Summary

This repository demonstrates a practical Kubernetes platform engineering approach:

- provision with Terraform
- deploy with GitOps
- package with Helm
- validate with CI
- operate with observability

That combination is what makes the project useful both as a learning artifact and as a strong interview conversation piece.
