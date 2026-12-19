variable "aws_region" {
  description = "AWS region to deploy resources into"
  type        = string
}

variable "project_name" {
  description = "Project prefix for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g., dev, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Two public subnet CIDR blocks"
  type        = list(string)
}

variable "availability_zones" {
  description = "Two Availability Zones matching the public subnets"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance (leave empty to auto-select latest Amazon Linux 2023)"
  type        = string
  default     = ""
}

variable "app_bucket_name" {
  description = "Globally unique name for the application S3 bucket"
  type        = string
}