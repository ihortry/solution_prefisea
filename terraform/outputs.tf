# The address of the website
output "website_url" {
  value = "http://${aws_lb.main.dns_name}"
}

# The address of the image storage; Helm needs it as "registry"
output "registry" {
  # Keep only the part before "/demo-backend"
  value = split("/", aws_ecr_repository.backend.repository_url)[0]
}

# The name of the pipeline's permission card
output "github_role_arn" {
  value = aws_iam_role.github.arn
}
