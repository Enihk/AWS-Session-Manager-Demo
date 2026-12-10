output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "instance_ids" {
  value = aws_instance.private[*].id
}

output "ssm_role_arn" {
  value = aws_iam_role.session_manager_role.arn
}

output "ssm_connect_commands" {
  description = "Copy/paste to start a session"
  value = [
    for id in aws_instance.private[*].id :
    "aws ssm start-session --target ${id} --region ${var.aws_region}"
  ]
}