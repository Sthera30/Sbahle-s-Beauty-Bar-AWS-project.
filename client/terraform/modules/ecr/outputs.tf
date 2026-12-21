 
output "repository_url" {
  description = "ECR repository URL"
  value       = aws_ecr_repository.this.repository_url
}

# From the ECR Repository I nicknamed this, give me an attribute called repository_url

output "repository_name" {
  description = "ECR repository name"
  value       = aws_ecr_repository.this.name
}

# From the ECR Repository I nicknames this, give me an attribute called name
