# AWSLabs

AWS infrastructure and Amazon EKS hands-on lab repository covering cluster provisioning, add-ons, IRSA, security testing manifests, and CLI references under `devendra0905`.

## Tech Stack

* AWS (EKS, EC2, IAM/IRSA, ELB, VPC CNI, CoreDNS, kube-proxy)
* `eksctl` and `kubectl`
* GitHub Actions (reusable CI/CD, lint, security scan, gh-pages)
* Dependabot (automated dependency updates)

## Repository Structure

* `.github/` — Centralized configuration and reusable GitHub Actions workflows connected to `CentralGitHubWorkflow`.
* `eks/` — Amazon EKS cluster configuration and Kubernetes manifests
  * `cluster-config.yaml` — `eksctl` cluster definition (`devendra-eks-lab`)
  * `irsa-example.yaml` — Sample IAM Roles for Service Accounts (IRSA) `ServiceAccount` and Deployment
  * `manifests/nginx-app.yaml` — Sample Nginx Deployment exposed via AWS LoadBalancer Service *(Note: use pinned tags like `nginx:1.27-alpine` in production instead of `nginx:latest`)*
  * `manifests/insecure-test.yaml` — Security-scan test manifest
* `docs/` — Supporting documentation and command references
  * `AWSLabs-commands.txt` — AWS CLI and EKS troubleshooting commands
* `README.md` — Project overview and documentation
* `releasenotes.md` — Release notes and update history

## Branch Strategy

* `master` — protected production/main branch
* `release` — working branch for changes and Pull Requests
* `gh-pages` — auto-generated release notes site

## Quick Start

    eksctl create cluster -f eks/cluster-config.yaml
    kubectl get nodes
    kubectl apply -f eks/manifests/nginx-app.yaml

For any query, please contact: [singh.devops2107@gmail.com](mailto:singh.devops2107@gmail.com)
