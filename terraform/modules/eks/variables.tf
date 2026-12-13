
variable "project_name" {
  description = "Prefix used for naming AWS resources."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.project_name))
    error_message = "Use 3–24 lowercase letters, digits, and hyphens, starting with a letter and ending with a letter or digit."
  }
}

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
}

variable "operator_cidr" {
  description = "Public IPv4 CIDR allowed to access the EKS public API endpoint."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.operator_cidr)) && can(regex("/32$", var.operator_cidr))
    error_message = "Provide a single IPv4 address with a /32 suffix."
  }
}

variable "subnet_ids" {
  description = "Private subnet IDs used by EKS."
  type        = list(string)
}

variable "node_instance_type" {
  description = "EC2 instance type used by EKS worker nodes."
  type        = string
  default     = "t3.medium"
}

variable "node_count" {
  description = "Desired number of EKS worker nodes."
  type        = number
  default     = 2

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 3
    error_message = "Node count must be between 1 and 3."
  }
}
