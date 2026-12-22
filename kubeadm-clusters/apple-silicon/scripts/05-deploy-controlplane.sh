#!/usr/bin/env bash

set -euo pipefail

POD_CIDR=10.244.0.0/16
CALICO_URL=https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests

sudo kubeadm init --pod-network-cidr=${POD_CIDR} --apiserver-advertise-address=${PRIMARY_IP}

mkdir -p ~/.kube
sudo cp /etc/kubernetes/admin.conf ~/.kube/config
sudo chown $(id -u):$(id -g) ~/.kube/config
chmod 600 ~/.kube/config
sudo kubeadm token create --print-join-command | sudo tee /tmp/join-command.sh > /dev/null
sudo chmod +x /tmp/join-command.sh

echo "Installing Calico for pod networking"
# The definitions must exist before the operator and custom resources are created
kubectl create -f ${CALICO_URL}/operator-crds.yaml
kubectl wait --for=condition=Established --timeout=60s \
    crd/installations.operator.tigera.io \
    crd/apiservers.operator.tigera.io \
    crd/goldmanes.operator.tigera.io \
    crd/whiskers.operator.tigera.io
kubectl create -f ${CALICO_URL}/tigera-operator.yaml

# Calico's default pool is 192.168.0.0/16, which would overlap most home networks
curl -fsSL ${CALICO_URL}/custom-resources.yaml | sed "s#192.168.0.0/16#${POD_CIDR}#" | kubectl create -f -

# The node becomes ready once the pod network is running
echo "Waiting for controlplane to be ready"
kubectl wait --for=condition=Ready node/controlplane --timeout=300s
