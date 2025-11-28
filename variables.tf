variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR for the private subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "AZ to place both subnets in (single-AZ design)"
  type        = string
  default     = "us-east-1a"
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "recreated-vpc"
}

variable "admin_ip" {
  type        = string
  description = "Your public IP for SSH (CIDR will be /32). Example: 1.2.3.4"
}

variable "key_name" {
  type        = string
  description = "Existing AWS key pair name"
}

variable "bastion_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "app_instance_type" {
  type    = string
  default = "t3.micro"
}

