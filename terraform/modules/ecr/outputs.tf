output "repository_urls" {
  description = "URLs of the frontend and backend ECR repositories."
  value = {
    for name, repository in aws_ecr_repository.app :
    name => repository.repository_url
  }
}

output "repository_arns" {
  description = "ARNs of the frontend and backend ECR repositories."
  value = {
    for name, repository in aws_ecr_repository.app :
    name => repository.arn
  }
}

output "repository_names" {
  description = "Names of the ECR repositories."
  value = {
    for name, repository in aws_ecr_repository.app :
    name => repository.name
  }
}
