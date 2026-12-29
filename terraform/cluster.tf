# PART 1: the cluster, the manager that decides what runs where

# A permission card (role) for the cluster
resource "aws_iam_role" "cluster" {
  name = "demo-cluster"
  # Only the Kubernetes service of AWS may use this card
  assume_role_policy = jsonencode({
    # The version of the AWS rule language, not a date to update
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })
}

# What the card allows: managing a cluster
resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# The cluster itself
resource "aws_eks_cluster" "main" {
  name = "demo"
  # The Kubernetes version
  version = "1.36"
  # Give the cluster its permission card
  role_arn = aws_iam_role.cluster.arn

  # Put the cluster in our network
  vpc_config {
    subnet_ids = data.aws_subnets.default.ids
  }

  # Decide who may use the cluster with AWS logins
  access_config {
    authentication_mode = "API"
    # The person who creates the cluster becomes its admin
    bootstrap_cluster_creator_admin_permissions = true
  }

  # Wait until the card has its permissions
  depends_on = [aws_iam_role_policy_attachment.cluster]
}

# PART 2: the nodes, the computers that run our apps

# A permission card (role) for the nodes
resource "aws_iam_role" "nodes" {
  name = "demo-nodes"
  # Only AWS computers (EC2) may use this card
  assume_role_policy = jsonencode({
    # The version of the AWS rule language, not a date to update
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

# What the card allows
resource "aws_iam_role_policy_attachment" "nodes" {
  # Repeat this block for each permission in the list
  for_each = toset([
    "AmazonEKSWorkerNodePolicy",          # join the cluster
    "AmazonEKS_CNI_Policy",               # give every pod an address
    "AmazonEC2ContainerRegistryReadOnly", # download our images
  ])
  role       = aws_iam_role.nodes.name
  policy_arn = "arn:aws:iam::aws:policy/${each.key}"
}

# The computers themselves
resource "aws_eks_node_group" "main" {
  node_group_name = "demo"
  # The cluster they work for
  cluster_name = aws_eks_cluster.main.name
  # Give the nodes their permission card
  node_role_arn = aws_iam_role.nodes.arn
  # Put them in our network
  subnet_ids = data.aws_subnets.default.ids
  # A small and cheap type of computer
  instance_types = ["t3.small"]

  # Always keep two of them
  scaling_config {
    min_size     = 2
    desired_size = 2
    max_size     = 2
  }

  # Wait until the card has its permissions
  depends_on = [aws_iam_role_policy_attachment.nodes]
}
