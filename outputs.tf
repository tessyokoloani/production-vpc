output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public_subnet_1.id
}

output "private_subnet_id" {
  value = aws_subnet.private_subnet_1.id
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "app_private_ip" {
  value = aws_instance.app.private_ip
}

output "nat_public_ip" {
  description = "Public Elastic IP attached to NAT Gateway"
  value       = aws_eip.nat_eip.public_ip
}

