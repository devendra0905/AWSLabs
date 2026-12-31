#!/bin/bash
exec > /var/log/k8s-join.log 2>&1
set -euo pipefail

# 0. Auto-inject Master & Key-Pair SSH Public Keys
mkdir -p /home/ec2-user/.ssh /root/.ssh

cat <<'KEYS' >> /home/ec2-user/.ssh/authorized_keys
<YOUR_MASTER_SSH_PUBLIC_KEY>
<YOUR_KEYPAIR_PUBLIC_KEY>
KEYS

cat <<'KEYS' >> /root/.ssh/authorized_keys
<YOUR_MASTER_SSH_PUBLIC_KEY>
<YOUR_KEYPAIR_PUBLIC_KEY>
KEYS

chown -R ec2-user:ec2-user /home/ec2-user/.ssh
chmod 700 /home/ec2-user/.ssh /root/.ssh
chmod 600 /home/ec2-user/.ssh/authorized_keys /root/.ssh/authorized_keys

# 1. Unique Hostname & Swap Disable (IMDSv2 compatible)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
hostnamectl set-hostname "$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-hostname)"
swapoff -a
sed -i '/ swap / s/^/#/' /etc/fstab

# 2. Kernel Modules & Sysctl Networking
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

# 3. Install & Configure containerd
dnf install -y containerd
mkdir -p /etc/containerd
containerd config default | tee /etc/containerd/config.toml > /dev/null
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
systemctl enable --now containerd

# 4. Install kubeadm & kubelet (v1.37)
cat <<REPO | tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.37/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.37/rpm/repodata/repomd.xml.key
exclude=kubelet kubeadm kubectl cri-tools kubernetes-cni
REPO

dnf install -y kubelet kubeadm --disableexcludes=kubernetes
systemctl enable --now kubelet

# 5. Wait for Master API Server (6443) to be reachable
MASTER_IP="<NEW_MASTER_PRIVATE_IP>"
for i in {1..15}; do
  if curl -sk --connect-timeout 5 "https://${MASTER_IP}:6443/version" > /dev/null; then
    echo "Master API server is reachable (attempt $i)."
    break
  fi
  echo "Waiting for Master API server... attempt $i"
  sleep 10
done

# 6. Auto-Join with Retry
for i in {1..5}; do
  if kubeadm join "${MASTER_IP}:6443" \
    --token "<NEW_KUBEADM_TOKEN>" \
    --discovery-token-ca-cert-hash "sha256:<NEW_CA_CERT_HASH>"; then
    echo "Successfully joined the cluster!"
    exit 0
  fi
  echo "kubeadm join failed on attempt $i, retrying in 15s..."
  kubeadm reset -f || true
  sleep 15
done

echo "ERROR: Failed to join cluster after retries."
exit 1
