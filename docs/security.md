# Security Overview

## Executive Summary

This project demonstrates a layered security model for a Kubernetes platform running on AWS. It is not presented as a fully production-certified security implementation. It is presented as a solid, interview-ready foundation that shows the right instincts and controls.

The important thing for recruiters and interviewers is that security is not bolted on at the end. It is visible in the architecture, the infrastructure definitions, the cluster design, and the CI workflows.

## Security Principles

The platform follows five core principles:

1. Least privilege where practical
2. Separation of duties between infrastructure and workloads
3. Git as the auditable source of truth
4. Identity-aware access for cloud-integrated controllers
5. Early validation in CI before changes reach the cluster

## Infrastructure Security

Terraform provisions foundational security controls in AWS:

- encrypted Terraform state
- state locking to avoid conflicting writes
- managed EKS control plane
- IAM roles for cluster and node responsibilities
- environment separation through dedicated stacks

These choices reduce common risks such as:

- state corruption
- manual drift
- uncontrolled infrastructure mutation
- weak auditability

## Identity And Access Management

### AWS IAM

AWS IAM is used for:

- Terraform execution permissions
- EKS cluster roles
- managed node group roles
- GitHub Actions OIDC federation

### IRSA

IAM Roles for Service Accounts are used so cluster services do not rely on broad node-level permissions.

Examples in this project:

- external-dns
- cluster-autoscaler
- cert-manager
- load balancer controller pattern

This is one of the most important security signals in the project. It shows awareness that Kubernetes controllers should assume narrowly scoped identities rather than inherit oversized worker node permissions.

## Kubernetes Security

### Namespace Segmentation

The repository uses dedicated namespaces for:

- `argocd`
- `ingress-nginx`
- `cert-manager`
- `monitoring`
- `networking`
- `security`
- `apps`

This improves operational clarity and creates cleaner security boundaries than a flat namespace model.

### RBAC

A platform read-only cluster role is defined to support safe visibility without granting mutation privileges. This is useful for:

- auditors
- support users
- read-only operators
- interview discussion around access patterns

### Network Policies

The base layer applies default deny network policies to important namespaces. This demonstrates the correct default stance:

traffic should be explicitly allowed, not implicitly trusted.

### Resource Controls

Resource quotas and limit ranges are included to prevent uncontrolled workload behavior and to establish multi-team safety guardrails.

## Application Security

The sample FastAPI service is intentionally simple, but it still demonstrates several good patterns:

- no embedded secrets in code
- configuration through environment variables
- explicit health endpoints
- non-root container user
- small dependency surface

These are not advanced controls, but they are the right defaults for a platform sample application.

## CI/CD Security

GitHub Actions helps shift validation left:

- Terraform syntax and structure are checked before merge
- Helm is linted before deployment
- Kubernetes manifests are rendered and schema validated
- Docker builds are automated instead of relying on ad hoc local steps

The Docker workflow is also designed to work with GitHub OIDC and AWS role assumption, which is significantly better than long-lived static AWS credentials in repository secrets.

## Current Security Gaps

This project is strong as a foundation, but a real production implementation would still need more controls.

The main gaps are:

- placeholder IAM policies that should be narrowed further
- no secret operator or secret synchronization mechanism yet
- no image signing or provenance verification
- no admission control framework such as Kyverno or Gatekeeper
- no vulnerability scanning workflows yet
- no runtime threat detection tooling

Calling out these gaps is not a weakness in an interview. It is a strength. It shows judgment and realism.

## Recommended Next Security Enhancements

### Short-Term Improvements

- add Trivy image scanning
- add Checkov or tfsec for Terraform scanning
- add secret scanning in CI
- replace broad AWS managed policies with custom least-privilege policies
- add branch protection and required status checks

### Medium-Term Improvements

- add External Secrets or Secrets Store CSI driver
- add Kyverno or OPA Gatekeeper for policy enforcement
- sign container images with Cosign
- add SBOM generation
- enforce pod security standards more comprehensively

### Advanced Improvements

- runtime threat detection with Falco
- EKS control plane audit log forwarding
- centralized SIEM integration
- canary policy enforcement tied to observability signals

## Interview Talking Points

If asked about security in this project, the strongest concise answer is:

“The platform uses layered security: encrypted remote state, IAM and IRSA for identity, namespace and RBAC separation in Kubernetes, default deny network policies, non-root containers for the sample app, and CI validation before changes are deployed. The foundation is solid, and I can clearly identify what I would add next for production hardening.”

That answer is practical and senior-level because it covers what exists, why it matters, and what comes next.
