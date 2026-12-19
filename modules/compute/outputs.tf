output "ec2_instance_id" {
  description = "ID of the EC2 web server instance"
  value       = aws_instance.web.id
}

output "elastic_ip" {
  description = "Elastic IP address associated with the EC2 instance"
  value       = aws_eip.web.public_ip
}

output "application_url" {
  description = "HTTP URL to access the deployed web application"
  value       = "http://${aws_eip.web.public_ip}"
}

output "s3_bucket_name" {
  description = "Name of the secure application S3 bucket"
  value       = aws_s3_bucket.app.id
}

output "iam_role_name" {
  description = "Name of the IAM role attached to EC2"
  value       = aws_iam_role.ec2_role.name
}