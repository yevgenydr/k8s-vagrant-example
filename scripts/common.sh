#!/bin/bash
set -euo pipefail

# Disable swap (required by Kubernetes)
echo ">>> [common] Disabling swap"
swapoff -a
sed -i '/\sswap\s/d' /etc/fstab

# Load kernel modules
cat <<EOF | tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF
modprobe overlay
modprobe br_netfilter

# Sysctl settings
echo ">>> [common] Setting sysctl params"
cat <<EOF | tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sysctl --system

# Install containerd
echo ">>> [common] Installing containerd"
apt-get update -qq
apt-get install -y -qq ca-certificates curl gnupg lsb-release apt-transport-https

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg
 
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null
 
apt-get update -qq
apt-get install -y -qq containerd.io

# Configure containerd with SystemdCgroup
echo ">>> [common] Configuring containerd"
mkdir -p /etc/containerd
containerd config default | tee /etc/containerd/config.toml > /dev/null
# Enable SystemdCgroup (required for kubeadm)
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl restart containerd
systemctl enable containerd

# Install kubeadm / kubelet / kubectl
KUBE_VERSION="1.29"
echo ">>> [common] Installing kubeadm, kubelet, kubectl (${KUBE_VERSION})"
curl -fsSL https://pkgs.k8s.io/core:/stable:/v${KUBE_VERSION}/deb/Release.key \
  | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
 
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] \
  https://pkgs.k8s.io/core:/stable:/v${KUBE_VERSION}/deb/ /" \
  | tee /etc/apt/sources.list.d/kubernetes.list
 
apt-get update -qq
apt-get install -y -qq kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl

echo ">>> [common] Enabling kubelet"
systemctl enable --now kubelet

echo ">>> [common] Done."