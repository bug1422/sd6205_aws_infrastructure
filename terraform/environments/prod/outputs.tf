output "aws_region" {
  description = "Region for the EKS and Systems Manager commands."
  value       = var.aws_region
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}

output "eks_cluster_name" {
  description = "Name used by aws eks update-kubeconfig."
  value       = module.eks.cluster_name
}

output "jenkins_instance_id" {
  description = "Instance ID used for a Systems Manager session."
  value       = module.jenkins.jenkins_instance_id
}

output "ecr_repository_urls" {
  description = "Private ECR URLs for frontend and backend image builds."
  value       = module.ecr.repository_urls
}

output "jenkins_namespace" {
  description = "Kubernetes namespace used by Jenkins."
  value       = var.jenkins_namespace
}
