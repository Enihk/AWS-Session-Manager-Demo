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
# Security Group for Session Manager (NAT scenario)
#############################################################
resource "aws_security_group" "session_manager_sg" {
  name        = "${var.project_name}-session-manager-sg"
  description = "SG for EC2 instances using Session Manager via NAT"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "${var.project_name}-session-manager-sg" }
}

# Least privilege possible over NAT: HTTPS 443 only
resource "aws_vpc_security_group_egress_rule" "sm_https_egress" {
  security_group_id = aws_security_group.session_manager_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS outbound to AWS SSM public endpoints via NAT"

  tags = { Name = "${var.project_name}-sm-https-egress" }
}