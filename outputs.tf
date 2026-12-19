output "vpc_id" {
  description = "VPC ID"
  value       = module.networking.vpc_id
}

output "ec2_instance_id" {
  description = "EC2 Instance ID"
  value       = module.compute.ec2_instance_id
}

output "elastic_ip" {
  description = "Elastic IP Address"
  value       = module.compute.elastic_ip
}

output "application_url" {
  description = "Live Web Application URL"
  value       = module.compute.application_url
}

output "s3_bucket_name" {
  description = "Secure Application S3 Bucket Name"
  value       = module.compute.s3_bucket_name
}

output "iam_role_name" {
  description = "EC2 IAM Role Name"
  value       = module.compute.iam_role_name
}