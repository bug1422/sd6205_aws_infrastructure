
output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.main.name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint."
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the cluster."
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

output "cluster_version" {
  description = "Kubernetes version running on the EKS cluster."
  value       = aws_eks_cluster.main.version
}

output "cluster_security_group_id" {
  description = "Cluster security group ID."
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "node_group_name" {
  description = "Name of the managed EKS node group."
  value       = aws_eks_node_group.workers.node_group_name
}

output "node_group_arn" {
  description = "ARN of the managed EKS node group."
  value       = aws_eks_node_group.workers.arn
}

output "worker_role_arn" {
  description = "IAM role ARN assumed by EKS worker nodes."
  value       = aws_iam_role.workers.arn
}

output "cluster_role_arn" {
  description = "IAM role ARN assumed by the EKS control plane."
  value       = aws_iam_role.eks.arn
}

output "ebs_csi_role_arn" {
  description = "IAM role ARN used by the EBS CSI driver."
  value       = aws_iam_role.ebs_csi.arn
}

output "eks_pod_identity_agent_addon_arn" {
  description = "ARN of the EKS Pod Identity Agent add-on."
  value       = aws_eks_addon.platform["eks-pod-identity-agent"].arn
}

output "vpc_cni_addon_arn" {
  description = "ARN of the VPC CNI add-on."
  value       = aws_eks_addon.vpc_cni.arn
}

output "ebs_csi_addon_arn" {
  description = "ARN of the EBS CSI add-on."
  value       = aws_eks_addon.ebs_csi.arn
}
