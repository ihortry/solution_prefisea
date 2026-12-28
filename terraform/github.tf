# Everything the deploy pipeline needs, so no AWS password is stored in GitHub

# Find the connection to GitHub that this AWS account already has
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# A permission card (role) for the pipeline
resource "aws_iam_role" "github" {
  name = "demo-github-deploy"
  # Only the main branch of our repository may use this card
  assume_role_policy = jsonencode({
    # The version of the AWS rule language, not a date to update
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = data.aws_iam_openid_connect_provider.github.arn }
      Condition = {
        StringEquals = {
          # The login must be meant for AWS
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          # The exact repository and branch; GitHub adds the ID numbers
          "token.actions.githubusercontent.com:sub" = "repo:ihortry@146896550/solution_prefisea@1514104263:ref:refs/heads/main"
        }
      }
    }]
  })
}

# Card permission 1: upload images
resource "aws_iam_role_policy_attachment" "github" {
  role       = aws_iam_role.github.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
}

# Card permission 2: find the address of our cluster
resource "aws_iam_role_policy" "github" {
  name = "find-cluster"
  role = aws_iam_role.github.name
  policy = jsonencode({
    # The version of the AWS rule language, not a date to update
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "eks:DescribeCluster"
      Resource = aws_eks_cluster.main.arn
    }]
  })
}

# Let the pipeline into the cluster
resource "aws_eks_access_entry" "github" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.github.arn
}

# Inside the cluster, it may change apps, but only in the "demo" namespace
resource "aws_eks_access_policy_association" "github" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_eks_access_entry.github.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"

  access_scope {
    type       = "namespace"
    namespaces = ["demo"]
  }
}
