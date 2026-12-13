variable "project_name" {
  description = "Prefix used for naming AWS resources."
  type        = string
}

variable "jenkins_instance_type" {
  description = "EC2 instance type for the Jenkins server."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the Jenkins security group."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets where Jenkins can reach the internet through NAT."
  type        = list(string)
}

variable "ecr_repository_arns" {
  description = "ECR repositories Jenkins may publish images to."
  type        = list(string)
}


