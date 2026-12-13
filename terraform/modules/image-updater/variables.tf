variable "project_name" {
  description = "Prefix used for AWS resource naming."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.project_name))
    error_message = "Use 3–24 lowercase letters, digits, and hyphens, starting with a letter and ending with a letter or digit."
  }
}

variable "cluster_name" {
  description = "EKS cluster that runs Argo CD Image Updater."
  type        = string
}

variable "cluster_arn" {
  description = "EKS cluster ARN used to scope the Pod Identity trust policy."
  type        = string
}

variable "frontend_repository_arn" {
  description = "Frontend ECR repository readable by Image Updater."
  type        = string
}
