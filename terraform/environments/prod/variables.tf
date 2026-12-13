variable "aws_region" {
  description = "AWS region approved for the assignment."
  type        = string
}

variable "aws_account_id" {
  description = "Expected 12-digit AWS account ID."
  type        = string

  validation {
    condition = (
      can(regex("^[0-9]{12}$", var.aws_account_id)) &&
      var.aws_account_id != "000000000000"
    )
    error_message = "Enter the 12-digit ID of your assigned AWS account."
  }
}

variable "operator_cidr" {
  description = "IPv4 CIDR allowed to access the public EKS API."
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.operator_cidr)) &&
      can(regex("/([1-9]|[12][0-9]|3[0-2])$", var.operator_cidr))
    )
    error_message = "Use a restricted IPv4 CIDR, such as your public IP with /32."
  }
}

variable "project_name" {
  description = "Prefix for AWS resource names."
  type        = string

  validation {
    condition = can(regex(
      "^[a-z][a-z0-9-]{1,22}[a-z0-9]$",
      var.project_name
    ))
    error_message = "Use 3–24 lowercase letters, digits, and hyphens, starting with a letter and ending with a letter or digit."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR for the lab VPC."
  type        = string
  default     = "10.62.0.0/16"

  validation {
    condition = (
      can(cidrnetmask(var.vpc_cidr)) &&
      can(regex("/(1[6-9]|2[0-2])$", var.vpc_cidr))
    )
    error_message = "Use an IPv4 CIDR with a /16 through /22 prefix."
  }
}

variable "kubernetes_version" {
  description = "EKS Kubernetes minor version."
  type        = string
  default     = "1.36"

  validation {
    condition     = can(regex("^1\\.[0-9]+$", var.kubernetes_version))
    error_message = "Use a Kubernetes minor version such as 1.36."
  }
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes."
  type        = string
  default     = "t3.medium"
}

variable "node_count" {
  description = "Desired number of EKS worker nodes."
  type        = number
  default     = 2

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 5
    error_message = "Node count must be between 1 and 5."
  }
}

variable "jenkins_instance_type" {
  description = "EC2 instance type for the private Jenkins server."
  type        = string
  default     = "t3.medium"
}

variable "jenkins_namespace" {
  description = "Kubernetes namespace used by Jenkins."
  type        = string
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway"
  type        = bool
  default     = false
}
