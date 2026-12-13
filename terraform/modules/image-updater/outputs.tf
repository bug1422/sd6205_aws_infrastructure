output "image_updater_role_name" {
  description = "IAM role name for Argo CD Image Updater."
  value       = aws_iam_role.image_updater.name
}

output "image_updater_role_arn" {
  description = "IAM role ARN associated with the Image Updater service account."
  value       = aws_iam_role.image_updater.arn
}

output "image_updater_policy_id" {
  description = "IAM policy attachment ID for Image Updater ECR access."
  value       = aws_iam_role_policy.image_updater.id
}

output "image_updater_pod_identity_association_id" {
  description = "EKS Pod Identity association ID."
  value       = aws_eks_pod_identity_association.image_updater.association_id
}