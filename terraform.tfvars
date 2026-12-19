aws_region          = "ap-south-1"
project_name        = "project03"
environment         = "prod"
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
availability_zones  = ["ap-south-1a", "ap-south-1b"]
instance_type       = "t3.micro"
app_bucket_name     = "guvipushparajs-app-bucket-project03"