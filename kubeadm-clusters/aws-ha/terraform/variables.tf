# Region to build in
variable "aws_region" {
  type    = string
  default = "us-east-1"
}


# Names of the EC2 instances to create, in addition to student-node.
# The KodeKloud AWS playground terminates instances beyond 5, so
# there is one worker, and student-node also acts as the load balancer.
locals {
  instances = [
    "controlplane01",
    "controlplane02",
    "controlplane03",
    "node01"
  ]
}

