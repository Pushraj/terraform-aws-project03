#!/bin/bash
set -e

# Update packages and install Nginx
yum update -y
yum install -y nginx

# Start and enable Nginx on boot
systemctl start nginx
systemctl enable nginx

# Deploy a custom landing page
cat <<EOF > /usr/share/nginx/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Project-03: Terraform & GitHub Actions</title>
  <style>
    body { font-family: Arial, sans-serif; text-align: center; padding: 60px; background: #f4f6f8; color: #222; }
    .card { background: #fff; max-width: 600px; margin: auto; padding: 40px; border-radius: 10px; box-shadow: 0 4px 12px rgba(0,0,0,0.08); }
    h1 { color: #0b5ed7; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Project-03 Deployed Successfully!</h1>
    <p>Provisioned on AWS using <strong>Terraform Modules</strong> and <strong>GitHub Actions CI/CD</strong>.</p>
    <p>Web server: <strong>Nginx on EC2</strong></p>
  </div>
</body>
</html>
EOF