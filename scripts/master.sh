#!/bin/bash
set -euo pipefail

MASTER_IP=${MASTER_IP:-"192.168.56.10"}
POD_CIDR=${POD_CIDR:-"10.244.0.0/16"}
JOIN_FILE="/vagrant/join-command.sh"

# Initialise the control plane
echo ">>> [master] Initialising Kubernetes cluster"
kubeadm init \
  --apiserver-advertise-address="$MASTER_IP" \
  --apiserver-cert-extra-sans="$MASTER_IP" \
  --pod-network-cidr="$POD_CIDR" \
  --node-name master-1 \
  --ignore-preflight-errors NumCPU,Mem

# Set up kubeconfig for vagrant user
echo ">>> [master] Configuring kubectl for vagrant user"
mkdir -p /home/vagrant/.kube
cp /etc/kubernetes/admin.conf /home/vagrant/.kube/config
chown vagrant:vagrant /home/vagrant/.kube/config

# Also make it available to root
export KUBECONFIG=/etc/kubernetes/admin.conf

# Install Flannel CNI (matches POD_CIDR 10.244.0.0/16)
echo ">>> [master] Installing Flannel CNI"
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

echo ">>> [master] Waiting for master node to become ready"
for i in $(seq 1 36); do
  STATUS=$(kubectl get node master-1 --no-headers 2>/dev/null | awk '{print $2}')
  [ "$STATUS" = "Ready" ] && break
  echo "  ... still waiting ($i/36)"
  sleep 5
done

# Save the join command for workers
echo ">>> [master] Generating worker join command"
JOIN_CMD=$(kubeadm token create --print-join-command)
echo "#!/bin/bash" > "${JOIN_FILE}"
echo "${JOIN_CMD} --node-name \$(hostname)" >> "${JOIN_FILE}"
chmod +x "${JOIN_FILE}"

echo ""
echo "======================================================"
echo "  Control Plane is ready!"
echo "  Master IP : ${MASTER_IP}"
echo "  Join file : ${JOIN_FILE}"
echo "======================================================"