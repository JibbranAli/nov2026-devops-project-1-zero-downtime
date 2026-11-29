variable "aws_region" {
  type        = string
  description = "AWS Region"
}

variable "cluster_name" {
  type        = string
  description = "Name of EKS CLuster"
}


variable "kubernetes_version" {
  type        = string
  description = "K8s Version"
}

variable "node_instance_type" {
  type        = string
  description = "Worker node EC2 Instance type "
}


variable "node_desired_size" {
  type        = number
  description = "No of worker nodes"
}


