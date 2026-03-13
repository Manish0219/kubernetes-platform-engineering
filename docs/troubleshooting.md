# Troubleshooting Guide

## Purpose

This guide provides a structured way to diagnose the most likely platform issues across Terraform, GitHub Actions, Argo CD, Kubernetes, Helm, and the sample FastAPI service.

It is written in an interview-friendly way on purpose. Strong engineers do not just build systems. They debug them methodically.

## Troubleshooting Philosophy

When something fails, diagnose in layers:

1. Is the infrastructure present?
2. Is the cluster reachable?
3. Is GitOps syncing correctly?
4. Are platform dependencies healthy?
5. Is the workload healthy?
6. Is traffic reaching the workload?
7. Are observability signals available?

This layered approach prevents random debugging and keeps incident response disciplined.

## Terraform Issues

### Symptom

`terraform init` or `terraform validate` fails.

### Likely Causes

- provider version mismatch
- backend configuration missing
- invalid variable references
- module output mismatch after refactoring

### What To Check

- provider version constraints in each stack
- module inputs and outputs
- backend configuration values
- formatting and syntax

### Practical Response

- run `terraform fmt -check -recursive terraform`
- run `terraform init -backend=false`
- run `terraform validate`
- compare environment stack references against module variable definitions

## GitHub Actions Failures

### Symptom

CI fails on Terraform, Docker, Helm, or deployment validation.

### Likely Causes

- missing GitHub secret or repository variable
- bad image tag or registry configuration
- invalid Helm values
- invalid Kubernetes resource schema

### What To Check

- `AWS_GITHUB_ACTIONS_ROLE_ARN`
- `ECR_REPOSITORY`
- workflow path filters
- recent chart or manifest changes

### Practical Response

- inspect the failed workflow step first, not the whole pipeline
- determine whether failure happened during render, lint, auth, or publish
- reproduce locally where possible with the same commands used in the workflow

## Argo CD Issues

### Symptom

An application is `OutOfSync`, `Missing`, or `Degraded`.

### Likely Causes

- repo URL or path mismatch
- sync wave ordering problem
- CRDs not installed before dependent resources
- invalid Helm values or Kustomize output
- placeholder values not replaced

### What To Check

- application source repo and path
- sync waves in application metadata annotations
- whether dependent controllers are already installed
- Argo CD events and application diff view

### Practical Response

- confirm wave 0 resources sync before wave 1 services
- confirm wave 1 controllers sync before wave 2 configs
- confirm workload apps do not depend on missing platform services

## Kubernetes Pod Issues

### Symptom

Pods are `Pending`, `CrashLoopBackOff`, or `NotReady`.

### Likely Causes

- image pull failure
- wrong image repository or tag
- insufficient cluster capacity
- bad environment variables
- readiness or liveness probe mismatch

### What To Check

- pod events
- container logs
- namespace quotas
- image repository in the Helm release values
- service account annotations for IRSA-backed components

### Practical Response

- describe the pod first
- inspect events before logs when the pod never starts
- inspect logs first when the container starts and crashes
- verify the image reference against the ECR repository actually created by Terraform

## Ingress And DNS Issues

### Symptom

The application deploys, but traffic does not reach it.

### Likely Causes

- ingress controller not healthy
- wrong ingress class
- DNS record not created
- certificate issuer not functioning
- service port mismatch

### What To Check

- ingress-nginx controller pods and service
- ingress resource host and class name
- external-dns logs
- cert-manager logs
- service target port vs container port

### Practical Response

- confirm ingress points to the correct service name and port
- confirm the ingress class is `nginx`
- confirm DNS hostnames match environment domains
- confirm the sample app listens on port `9898`

## Metrics And Monitoring Issues

### Symptom

The app is running, but no metrics or dashboards appear.

### Likely Causes

- Prometheus stack not healthy
- `ServiceMonitor` label mismatch
- metrics path mismatch
- dashboard config map not detected by Grafana sidecar

### What To Check

- Prometheus and Grafana pods in `monitoring`
- `ServiceMonitor` selector labels
- exposed `/metrics` endpoint
- Grafana dashboard sidecar settings

### Practical Response

- verify the service has the labels expected by the `ServiceMonitor`
- verify the app exposes `/metrics`
- verify the chart rendered the dashboard config map

## FastAPI Sample App Issues

### Symptom

The sample service deploys, but behavior is not as expected.

### What The App Should Do

- return service metadata from `/`
- return `ok` from `/healthz`
- return `ready` from `/readyz`
- expose Prometheus metrics from `/metrics`

### Likely Causes

- image not rebuilt after code changes
- incorrect container image in Argo CD values
- port mismatch between container, service, and ingress

### Practical Response

- verify the image tag being deployed
- verify Helm values for `service.port` and `service.targetPort`
- verify container listens on `9898`

## Most Common Portfolio-Project Failure Modes

For projects like this, the most common issues are not deep Kubernetes bugs. They are consistency problems:

- Terraform creates one name, but Argo CD references another
- Helm expects one port, but the app serves another
- IAM role names in manifests do not match provisioned roles
- placeholder values are left in place during final testing

This project has enough moving parts that consistency is part of the engineering challenge. That is normal and worth discussing in an interview.

## Best Interview Answer For Troubleshooting

If asked how you would troubleshoot this platform, a strong concise answer is:

“I would debug it layer by layer: Terraform and infrastructure first, then cluster reachability, then Argo CD sync state, then platform services, then the workload, then ingress and DNS, and finally observability. That keeps the problem space small and avoids guessing.”

That answer signals maturity immediately because it shows process, not panic.
