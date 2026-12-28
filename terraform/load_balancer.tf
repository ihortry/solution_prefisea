# The way of a visitor: port 80 -> load balancer -> port 30080 on a node

# The firewall of the load balancer
resource "aws_security_group" "lb" {
  name   = "demo-load-balancer"
  vpc_id = data.aws_vpc.default.id

  # In: everyone on the internet, but only on port 80
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Out: anywhere ("-1" means any kind of traffic)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# The firewall of the nodes: let in the load balancer on port 30080
resource "aws_vpc_security_group_ingress_rule" "nodes" {
  # Add this rule to the firewall that EKS made for the nodes
  security_group_id = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
  # Accept traffic only from the load balancer
  referenced_security_group_id = aws_security_group.lb.id
  # The same number as nodePort in chart/values.yaml
  from_port   = 30080
  to_port     = 30080
  ip_protocol = "tcp"
}

# The load balancer: the front door
resource "aws_lb" "main" {
  name            = "demo"
  subnets         = data.aws_subnets.default.ids
  security_groups = [aws_security_group.lb.id]
}

# The list of nodes that can answer visitors on port 30080
resource "aws_lb_target_group" "frontend" {
  name     = "demo-frontend"
  vpc_id   = data.aws_vpc.default.id
  port     = 30080
  protocol = "HTTP"
}

# The rule: send everyone who comes to port 80 to that list
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
}

# Put our nodes on the list
resource "aws_autoscaling_attachment" "nodes" {
  # The group of computers that EKS created
  autoscaling_group_name = aws_eks_node_group.main.resources[0].autoscaling_groups[0].name
  lb_target_group_arn    = aws_lb_target_group.frontend.arn
}
