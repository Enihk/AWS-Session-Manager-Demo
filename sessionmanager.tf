#############################################################
# IAM Role for Session Manager
#############################################################
resource "aws_iam_role" "session_manager_role" {
  name = "${var.project_name}-session-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = { Name = "${var.project_name}-session-manager-role" }
}

resource "aws_iam_role_policy_attachment" "session_manager_policy" {
  role       = aws_iam_role.session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "session_manager_profile" {
  name = "${var.project_name}-session-manager-profile"
  role = aws_iam_role.session_manager_role.name
  tags = { Name = "${var.project_name}-session-manager-profile" }
}

#############################################################
# Security Groups (least privilege)
#############################################################

# SG attached to EC2 instances
resource "aws_security_group" "session_manager_sg" {
  name        = "${var.project_name}-session-manager-sg"
  description = "SG for EC2 instances using Session Manager via VPC endpoints"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "${var.project_name}-session-manager-sg" }
}

# SG attached to the interface endpoints
resource "aws_security_group" "vpc_endpoint_sg" {
  name        = "${var.project_name}-vpc-endpoint-sg"
  description = "SG for SSM interface endpoints"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "${var.project_name}-vpc-endpoint-sg" }
}

# EC2 -> endpoints: only HTTPS 443, referenced by SG (not 0.0.0.0/0)
resource "aws_vpc_security_group_egress_rule" "sm_https_to_endpoints" {
  security_group_id            = aws_security_group.session_manager_sg.id
  referenced_security_group_id = aws_security_group.vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound to SSM VPC endpoints only"
}

# Endpoints <- VPC: only HTTPS 443 from the VPC CIDR
resource "aws_vpc_security_group_ingress_rule" "vpce_https_in" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  cidr_ipv4         = var.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"
}

# Endpoint ENIs need outbound to reach the AWS service backend
resource "aws_vpc_security_group_egress_rule" "vpce_all_out" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound for VPC endpoint functionality"
}

#############################################################
# VPC Interface Endpoints for SSM
#############################################################
locals {
  ssm_endpoints = ["ssm", "ssmmessages", "ec2messages"]
}

resource "aws_vpc_endpoint" "ssm" {
  for_each            = toset(local.ssm_endpoints)
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.private[*].id
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true # <------Here 

  tags = { Name = "${var.project_name}-${each.key}-endpoint" }
}