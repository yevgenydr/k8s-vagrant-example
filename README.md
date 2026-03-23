# Kubernetes HA 3-Node Cluster — Vagrant

A local Kubernetes cluster with **1 Control Plane + 2 Workers** running on VirtualBox via Vagrant.

## Cluster Layout
 
| VM name       | Role          | IP              | RAM   | CPUs |
|---------------|---------------|-----------------|-------|------|
| k8s-master-1  | Control Plane | 192.168.56.10   | 2 GB  | 2    |
| k8s-worker-1  | Worker        | 192.168.56.11   | 2 GB  | 2    |
| k8s-worker-2  | Worker        | 192.168.56.12   | 2 GB  | 2    |
 
**Software versions:** Ubuntu 22.04 · Kubernetes 1.29 · containerd · Flannel CNI

---
 
## Prerequisites (Windows)
 
1. **VirtualBox** ≥ 7.0 — https://www.virtualbox.org/wiki/Downloads
2. **Vagrant** ≥ 2.4 — https://developer.hashicorp.com/vagrant/downloads

---
 
## Folder Structure
 
```
k8s-ha-cluster/
├── Vagrantfile
└── scripts/
    ├── common.sh   ← installed on all nodes
    ├── master.sh   ← control-plane init
    └── worker.sh   ← worker join
```

---
 
## Quick Start
 
Open **PowerShell** (or CMD) in the project folder:
 
```powershell
# 1. Bring up the whole cluster (takes ~10-15 min first run)
vagrant up
 
# 2. SSH into the master
vagrant ssh master-1
 
# 3. Check all nodes are Ready
kubectl get nodes -o wide
```
 
## Architecture Diagram
 
```
  Windows Host (VirtualBox / NAT + Host-Only)
  ┌──────────────────────────────────────────┐
  │                                          │
  │  ┌──────────────┐   192.168.56.10        │
  │  │  master-1    │  (Control Plane)       │
  │  │  kubeadm     │  etcd, API Server      │
  │  │  flannel     │  Scheduler, CM         │
  │  └──────┬───────┘                        │
  │         │  Host-Only Network             │
  │   ┌─────┴──────────┐                     │
  │   │                │                     │
  │  ┌┴─────────────┐ ┌┴─────────────┐       │
  │  │ k8s-worker-1 | │ k8s-worker-2 │       │
  │  │ .56.11       │ │ .56.12       │       │
  │  └──────────────┘ └──────────────┘       │
  └──────────────────────────────────────────┘
```

## Useful Commands
 
### Vagrant (run from project folder on Windows)
 
```powershell
vagrant up               # Start all VMs
vagrant halt             # Stop all VMs (saves state)
vagrant destroy          # Delete all VMs
vagrant status           # Show VM status
vagrant ssh master-1     # SSH into master-1
vagrant ssh worker-1     # SSH into worker-1
vagrant ssh worker-2     # SSH into worker-2
vagrant reload master-1  # Restart a specific VM
```