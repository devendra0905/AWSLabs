# AWSLabs

## Release Notes

**Date** - **31 December 2026**

- Added sanitized `Master-EC2-Instance` disaster recovery snapshot (`backups/master-ec2-snapshot-2026-12-30/`) including system inventory and Launch Template user-data template.
- Added `scripts/bootstrap-master.sh` to recreate the Master EC2 DevOps stack (`git`, `gh`, `awscli`, `docker`, `terraform`, `ansible`, `java 21`, `jenkins`, `containerd`, `kubeadm`/`kubelet`/`kubectl` v1.37) on Amazon Linux 2023.

---

**Date** - **30 December 2026**

EKS Best Practices, IRSA Example & Documentation Sync
- Renamed `docs/aws-commands.txt` to `docs/AWSLabs-commands.txt` to standardize command file naming across repositories.
- Added `eks/irsa-example.yaml` demonstrating IAM Roles for Service Accounts (IRSA) with resource requests/limits and pinned AWS CLI image tag.
- Synced `README.md` repository structure with actual paths (`eks/cluster-config.yaml`, `eks/irsa-example.yaml`, `eks/manifests/`, and `docs/AWSLabs-commands.txt`).
- Added a production best-practice note recommending pinned image tags (`nginx:1.27-alpine`) instead of `nginx:latest`.

---
**Date** - **27 December 2026**

AWS EKS Hands-On Lab (`devendra-eks-lab`)
- Provisioned an Amazon EKS cluster (`v1.37`, `ap-southeast-2`) using `eksctl` with a managed node group of 2 `t3.small` instances (`Amazon Linux 2023`).
- Added `eks/cluster-config.yaml` and core EKS add-ons configuration (`vpc-cni`, `coredns`, `kube-proxy`, and default `metrics-server`).
- Created and deployed `eks/manifests/nginx-app.yaml` (`nginx:latest` deployment with 2 replicas exposed via an AWS LoadBalancer Service).
- Verified cluster health (`kubectl get nodes`, `kubectl get pods -n kube-system`), resource metrics (`kubectl top`), and live public access via the AWS ELB DNS endpoint.
- Executed clean teardown by deleting the LoadBalancer service manifest first followed by `eksctl delete cluster` to avoid orphaned ELB resources and ongoing cloud costs.

---
**Date** - **24 December 2026**

- Added a consolidated `aws-commands.txt` file containing essential AWS CLI commands from basic to advanced.

---
**Date** - **24 December 2026**

- Initialized repository with standardized template files and documentation.
- Configured standard branches (`master`, `release`) and automated GitHub Pages deployment.
- Pre-configured centralized, reusable GitHub Actions workflows connected to `CentralGitHubWorkflow`.

---
For any query, please contact: [singh.devops2107@gmail.com](mailto:singh.devops2107@gmail.com)
