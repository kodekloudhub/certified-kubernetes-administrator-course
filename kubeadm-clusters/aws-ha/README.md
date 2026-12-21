# Kubeadm HA on AWS EC2

Updated December 2026

This guide shows how to install a 4 node highly-available kubeadm cluster (three control plane nodes and one worker) on AWS EC2 instances. If using the KodeKloud AWS Playground environment, please ensure you have selected region `us-east-1` (N. Virginia) from the region selection at the top right of the AWS console. To maintain compatibility with the playground permissions, we will use the following EC2 instance configuration.

* Instance type: `t3.medium`
* Operating System: Ubuntu 24.04 (at time of writing)
* Storage: `gp3`, 8GB

**KodeKloud AWS Playground restriction**<br/>
The playground terminates EC2 instances if more than 5 are running. To stay within that limit, this lab builds 5 instances: three control plane nodes, one worker node, and `student-node`, which also runs the load balancer for the API servers. A production cluster would have more worker nodes and a separate (usually cloud provided) load balancer.

Note that this is an exercise in simply getting a cluster running and is a learning exercise only! It will not be suitable for serving workloads to the internet, nor will it be properly secured, otherwise this guide would be three times longer! It should not be used as a basis for building a production cluster.

[Get Started](./docs/01-prerequisites.md)
