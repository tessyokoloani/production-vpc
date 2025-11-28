resource "aws_instance" "app" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.app_instance_type
  subnet_id                   = aws_subnet.private_subnet_1.id
  associate_public_ip_address = false

  # Use the existing AWS key pair
  key_name = data.aws_key_pair.existing.key_name

  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = file("${path.module}/user_data/app_user_data.sh")

  tags = {
    Name = "${var.name_prefix}-app"
  }
}


