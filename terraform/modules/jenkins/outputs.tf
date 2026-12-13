output "jenkins_instance_id" {
  description = "ID of the Jenkins EC2 instance."
  value       = aws_instance.jenkins.id
}

output "jenkins_private_ip" {
  description = "Private IP address of the Jenkins server."
  value       = aws_instance.jenkins.private_ip
}

output "jenkins_iam_role_arn" {
  description = "IAM role ARN assigned to Jenkins."
  value       = aws_iam_role.jenkins.arn
}

output "jenkins_security_group_id" {
  description = "Security group attached to the Jenkins instance."
  value       = aws_security_group.jenkins.id
}

output "jenkins_instance_profile_name" {
  description = "Instance profile attached to the Jenkins EC2 instance."
  value       = aws_iam_instance_profile.jenkins.name
}
