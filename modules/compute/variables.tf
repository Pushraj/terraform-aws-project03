variable "project_name" {
  description = "Prefix used when naming compute and storage resources"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g., dev, prod)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "public_subnet_id" {
  description = "ID of the public subnet where EC2 will be launched"
  type        = string
}

variable "security_group_id" {
  description = "ID of the Security Group attached to EC2"
  type        = string
}

variable "app_bucket_name" {
  description = "Globally unique name for the application S3 bucket"
  type        = string
}