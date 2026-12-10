variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "profile" {
  description = "AWS CLI profile for preferred account"
  type        = string
}


variable "project_name" {
  description = "Project name prefix for all resources"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the 3 public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDRs for the 3 private subnets"
  type        = list(string)
}

variable "azs" {
  description = "Availability zones (must match subnet count)"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "instance_count" {
  description = "Number of private EC2 instances"
  type        = number
}