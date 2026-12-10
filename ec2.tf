resource "aws_instance" "private" {
  count                       = var.instance_count
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private[count.index % length(aws_subnet.private)].id
  vpc_security_group_ids      = [aws_security_group.session_manager_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.session_manager_profile.name
  associate_public_ip_address = false

  tags = { Name = "${var.project_name}-private-${count.index + 1}" }
}