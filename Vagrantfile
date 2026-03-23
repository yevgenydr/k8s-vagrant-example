# -*- mode: ruby -*-
# vi: set ft=ruby :

BOX_IMAGE  = "bento/ubuntu-22.04"
MASTER_IP  = "192.168.56.10"
WORKER_IPS = ["192.168.56.11", "192.168.56.12"]
POD_CIDR   = "10.244.0.0/16" # Flannel default

Vagrant.configure("2") do |config|
 
  config.vm.box = BOX_IMAGE
  config.vm.box_check_update = false
  config.vm.boot_timeout = 600
  config.vm.synced_folder ".", "/vagrant"
 
  # Shared provisioning
  config.vm.provision "shell", path: "scripts/common.sh"
 
  # Control Plane (master)
  config.vm.define "master-1" do |node|
    node.vm.hostname = "master-1"
    node.vm.network "private_network", ip: MASTER_IP
 
    node.vm.provider "virtualbox" do |vb|
      vb.name   = "k8s-master-1"
      vb.memory = 2048
      vb.cpus   = 2
    end
 
    node.vm.provision "shell",
      path: "scripts/master.sh",
      env: { "MASTER_IP" => MASTER_IP, "POD_CIDR" => POD_CIDR }
  end
 
  # Worker Nodes
  WORKER_IPS.each_with_index do |ip, i| 
    config.vm.define "worker-#{i + 1}" do |node|
      node.vm.hostname = "worker-#{i + 1}"
      node.vm.network "private_network", ip: ip
 
      node.vm.provider "virtualbox" do |vb|
        vb.name   = "k8s-worker-#{i + 1}"
        vb.memory = 2048
        vb.cpus   = 2
      end
 
      node.vm.provision "shell",
        path: "scripts/worker.sh",
        env: { "MASTER_IP" => MASTER_IP }
    end
  end
end
