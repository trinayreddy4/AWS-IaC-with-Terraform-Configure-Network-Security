variable "aws_region" {
  description = "AWS region where resources are created"
  type        = string
}

variable "project_id" {
  description = "Project identifier used for naming and tagging resources"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "public_instance_id" {
  description = "Instance ID of the public EC2 instance"
  type        = string
}

variable "private_instance_id" {
  description = "Instance ID of the private EC2 instance"
  type        = string
}

variable "public_instance_eni_id" {
  description = "Network interface ID of the public EC2 instance"
  type        = string
}

variable "private_instance_eni_id" {
  description = "Network interface ID of the private EC2 instance"
  type        = string
}

variable "allowed_ip_range" {
  description = "List of IP CIDR ranges allowed to access the infrastructure"
  type        = list(string)
}
