output "vpc_id" {
  value = aws_vpc.main.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.igw.id
}

output "nat_gateway_id" {
  value = aws_nat_gateway.nat.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "private_route_table_ids" {
  value = aws_route_table.private[*].id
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