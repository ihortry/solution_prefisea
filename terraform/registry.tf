# The storage for the backend images
resource "aws_ecr_repository" "backend" {
  name = "demo-backend"
  # "terraform destroy" may delete it even with images inside
  force_delete = true
}

# The storage for the frontend images
resource "aws_ecr_repository" "frontend" {
  name = "demo-frontend"
  # "terraform destroy" may delete it even with images inside
  force_delete = true
}
