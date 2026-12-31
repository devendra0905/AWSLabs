#!/usr/bin/env bash
set -euo pipefail

# Bootstrap script for Master-EC2-Instance (Amazon Linux 2023, x86_64)
# Installs core DevOps stack: git, gh, jq, awscli, docker, terraform, ansible, java 21, jenkins, containerd, k8s v1.37

if [[ "$EUID" -ne 0 ]]; then
  echo "Please run as root (sudo bash bootstrap-master.sh)"
  exit 1
fi

echo "=== 1. System Update & Base Tools ==="
dnf update -y
dnf install -y git jq unzip tar wget curl dnf-plugins-core python3-pip

echo "=== 2. GitHub CLI (gh) ==="
dnf install -y 'dnf-command(config-manager)'
dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo
dnf install -y gh

echo "=== 3. AWS CLI v2 ==="
if ! command -v aws >/dev/null 2>&1; then
  curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
  unzip -q /tmp/awscliv2.zip -d /tmp
  /tmp/aws/install
  rm -rf /tmp/aws /tmp/awscliv2.zip
fi

echo "=== 4. Docker ==="
dnf install -y docker
systemctl enable --now docker
usermod -aG docker ec2-user || true

echo "=== 5. Terraform ==="
dnf config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
dnf install -y terraform

echo "=== 6. Ansible ==="
pip3 install --upgrade pip
pip3 install ansible

echo "=== 7. Java 21 (Corretto) & Jenkins ==="
dnf install -y java-21-amazon-corretto
wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
dnf install -y jenkins
systemctl enable --now jenkins

echo "=== 8. Kubernetes Prerequisites (Swap off, modules, sysctl) ==="
swapoff -a
sed -i '/ swap / s/^/#/' /etc/fstab

cat <<MOD | tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
MOD
modprobe overlay
modprobe br_netfilter

cat <<SYSCTL | tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
SYSCTL
sysctl --system

echo "=== 9. containerd ==="
dnf install -y containerd
mkdir -p /etc/containerd
containerd config default | tee /etc/containerd/config.toml > /dev/null
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
systemctl enable --now containerd

echo "=== 10. Kubernetes v1.37 (kubeadm, kubelet, kubectl) ==="
cat <<REPO | tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.37/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.37/rpm/repodata/repomd.xml.key
exclude=kubelet kubeadm kubectl cri-tools kubernetes-cni
REPO

dnf install -y kubelet kubeadm kubectl --disableexcludes=kubernetes
systemctl enable --now kubelet

echo "=== Bootstrap Complete! Tool Versions ==="
git --version
gh --version | head -n 1
aws --version
docker --version
terraform --version | head -n 1
ansible --version | head -n 1
java -version 2>&1 | head -n 1
jq --version
kubeadm version
kubectl version --client
