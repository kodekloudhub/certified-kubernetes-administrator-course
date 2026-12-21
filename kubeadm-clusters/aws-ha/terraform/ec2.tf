###############################################################
#
# This file contains configuration for all EC2 resources
# ENI, EC2 instance, key-pair, ENI->Security group associations
# and key pair for logging in.
#
###############################################################

# Create an SSH key pair for logging into the EC2 instances
# Security note:
# Generally not good practice to generate keys like this in Terraform
# as the key material is stored in the state file.
# Key pairs should be created externally and passed to Terraform as
# a variable.
resource "tls_private_key" "key_pair" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Save the private key to local .ssh directory so it can be used by SSH clients.
# A dedicated file name is used so that any existing id_rsa is not overwritten.
resource "local_sensitive_file" "pem_file" {
  filename        = "${data.localos_folders.folders.ssh}/kube_kp.pem"
  file_permission = "600"
  content         = tls_private_key.key_pair.private_key_pem
}

# Upload the public key of the key pair to AWS so it can be added to the instances
resource "aws_key_pair" "kube_kp" {
  key_name   = "kube_kp"
  public_key = trimspace(tls_private_key.key_pair.public_key_openssh)
}

# Create one network interfaces (ENI) for each kubenode.
# We need to create these spearately from the instances themselves to prevent
# a circular dependency when setting up host files in the EC2 instances - we
# need to know the IP addresses the nodes will have before they are actually
# created.
# Source/destination check is disabled so that the nodes can forward
# pod traffic that Calico routes without encapsulation.
resource "aws_network_interface" "kubenode" {
  for_each  = { for idx, inst in local.instances : inst => idx }
  subnet_id = data.aws_subnets.public.ids[each.value % 3]
  security_groups = [
    aws_security_group.egress_all.id,
    aws_security_group.calico.id,
    startswith(each.key, "controlplane") ? aws_security_group.controlplane.id : aws_security_group.workernode.id
  ]
  source_dest_check = false
  tags = {
    Name = local.instances[each.value]
  }
}

# Create the kube node instances
# The user_data will set the hostname and entries for
# all nodes in /etc/hosts
resource "aws_instance" "kubenode" {
  for_each      = toset(local.instances)
  ami           = data.aws_ami.ubuntu.image_id
  key_name      = aws_key_pair.kube_kp.key_name
  instance_type = "t3.medium"
  primary_network_interface {
    network_interface_id = aws_network_interface.kubenode[each.value].id
  }
  # source_dest_check is set on the network interface. It cannot be set here
  # together with primary_network_interface, but defaults to true, so ignore it
  # to stop terraform from turning it back on.
  lifecycle {
    ignore_changes = [source_dest_check]
  }
  tags = {
    "Name" = each.value
  }
  user_data = <<-EOT
              #!/usr/bin/env bash
              hostnamectl set-hostname ${each.value}
              cat <<EOF >> /etc/hosts
              ${aws_instance.student_node.private_ip} loadbalancer student-node
              ${aws_network_interface.kubenode["controlplane01"].private_ip} controlplane01
              ${aws_network_interface.kubenode["controlplane02"].private_ip} controlplane02
              ${aws_network_interface.kubenode["controlplane03"].private_ip} controlplane03
              ${aws_network_interface.kubenode["node01"].private_ip} node01
              EOF
              echo "PRIMARY_IP=$(ip route | grep default | awk '{ print $9 }')" >> /etc/environment
              EOT
}

# Create the student_node
# The user_data will set the hostname and entries for
# all nodes in /etc/hosts. student-node also runs the load balancer
# for the API servers, so it is given the name loadbalancer too.
resource "aws_instance" "student_node" {
  ami           = data.aws_ami.ubuntu.image_id
  instance_type = "t3.small"
  key_name      = aws_key_pair.kube_kp.key_name
  vpc_security_group_ids = [
    aws_security_group.student_node.id,
    aws_security_group.egress_all.id
  ]
  tags = {
    "Name" = "student_node"
  }
  user_data = <<-EOT
              #!/usr/bin/env bash
              hostnamectl set-hostname "student-node"
              echo "${tls_private_key.key_pair.private_key_pem}" > /home/ubuntu/.ssh/id_rsa
              chown ubuntu:ubuntu /home/ubuntu/.ssh/id_rsa
              chmod 600 /home/ubuntu/.ssh/id_rsa
              curl -sS https://starship.rs/install.sh | sh -s -- -y
              echo 'eval "$(starship init bash)"' >> /home/ubuntu/.bashrc
              cat <<EOF >> /etc/hosts
              $(ip route | grep default | awk '{ print $9 }') loadbalancer
              ${aws_network_interface.kubenode["controlplane01"].private_ip} controlplane01
              ${aws_network_interface.kubenode["controlplane02"].private_ip} controlplane02
              ${aws_network_interface.kubenode["controlplane03"].private_ip} controlplane03
              ${aws_network_interface.kubenode["node01"].private_ip} node01
              EOF
              EOT
}
