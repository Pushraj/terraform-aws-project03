# Project-03: Automated AWS Infrastructure with Terraform & GitHub Actions

Automated provisioning of AWS networking, compute, storage, and IAM resources in `ap-south-1` (Mumbai) using reusable Terraform modules, an S3 remote backend, and a GitHub Actions CI/CD pipeline with plan artifacts and a manual approval gate.

## Architecture & Repository Structure

```text
terraform-aws-project03/
├── .github/
│   └── workflows/
│       └── terraform.yml       # CI/CD workflow (fmt, init, validate, plan, manual approval, apply)
├── modules/
│   ├── networking/
│   │   ├── main.tf             # VPC, 2 public subnets, IGW, route table & associations, web SG
│   │   ├── outputs.tf
│   │   └── variables.tf
│   └── compute/
│       ├── main.tf             # EC2 web server, Elastic IP, IAM role & S3 bucket resources
│       ├── outputs.tf
│       ├── user_data.sh        # Installs and starts Nginx with the Project-03 landing page
│       └── variables.tf
├── .gitignore                  # Excludes .terraform/, *.tfstate, and local artifacts
├── backend.tf                  # S3 remote state backend configuration
├── main.tf                     # Root module wiring networking and compute modules
├── outputs.tf                  # Exposed deployment outputs (URL, IDs, bucket, IAM role)
├── providers.tf                # AWS provider configuration (ap-south-1)
├── terraform.tfvars            # Environment input values
└── variables.tf                # Root variable definitions
```

### Core Resources Provisioned (17 Total)
- **Networking (`modules/networking`)**: Custom VPC, two public subnets, Internet Gateway, public route table with subnet associations, and a web Security Group allowing HTTP traffic (port 80).
- **Compute & Identity (`modules/compute`)**: EC2 instance running Nginx (configured via `user_data.sh`), Elastic IP attached to the web server, EC2 IAM role (`project03-prod-ec2-role`), and an application S3 bucket (`guvipushparajs-app-bucket-project03`).
- **Remote State (`backend.tf`)**: State stored in S3 at `s3://guvipushparajs-tfstate-project03/prod/terraform.tfstate` (`ap-south-1`, Bucket owner enforced).

## CI/CD Pipeline (`.github/workflows/terraform.yml`)

The workflow **`Terraform AWS Infrastructure CI/CD`** runs on pushes to `main` and splits deployment into two jobs:

1. **`Format, Init, Validate & Plan`**
   - Checks out code (`actions/checkout@v4`)
   - Authenticates to AWS using OIDC (`aws-actions/configure-aws-credentials@v4` with repository secret `AWS_ROLE_ARN` and `env.AWS_REGION`)
   - Installs Terraform (`hashicorp/setup-terraform@v3`, `terraform_wrapper: false`)
   - Runs `terraform fmt -check -recursive`, `terraform init`, `terraform validate`, and `terraform plan -out=tfplan`
   - Uploads the generated `tfplan` artifact (`actions/upload-artifact@v4`)

2. **`Approval, Apply & Validate Infrastructure`**
   - Protected by a **manual review gate** using the GitHub `production` environment
   - Downloads the plan artifact, runs `terraform apply`, and checks the live Nginx endpoint for an HTTP 200 response

### OIDC Setup Configured
- **IAM OIDC Provider**: `token.actions.githubusercontent.com` (`aud`: `sts.amazonaws.com`)
- **IAM Role**: `github-actions-terraform-project03`
- **Trust Policy Scope**: `repo:Pushraj/terraform-aws-project03:*` (and lowercase `repo:pushraj/terraform-aws-project03:*`)
- **GitHub Actions Secret**: `AWS_ROLE_ARN`

## Deployment Execution & Sandbox Note

Although the repository, OIDC provider, IAM trust policy, `AWS_ROLE_ARN` secret, and workflow YAML are all configured properly, external GitHub Actions authentication was blocked inside the GUVI AWS sandbox environment (likely due to account-level/organization policy restrictions):

1. **OIDC Assumption Blocked**: `aws-actions/configure-aws-credentials@v4` failed with:
   ```text
   Error: Could not assume role with OIDC: Not authorized to perform sts:AssumeRoleWithWebIdentity
   ```
   *(AWS also enforced that the OIDC trust policy keep `token.actions.githubusercontent.com:sub` or `job_workflow_ref` scoped rather than open to all subjects.)*
2. **Static Access Key Fallback Blocked**: Attempting to create IAM keys for `guvipushparajs` failed with an explicit deny in an identity-based policy:
   ```text
   AccessDenied: ... is not authorized to perform: iam:CreateAccessKey on resource: user guvipushparajs with an explicit deny in an identity-based policy
   ```
   *(A non-blocking Node.js 20 deprecation annotation for `actions/checkout@v4` and `aws-actions/configure-aws-credentials@v4` also appeared in the run logs.)*

To complete the deployment and verify the Terraform modules end to end, the repository was cloned and applied directly inside the pre-authenticated **AWS CloudShell** session in `ap-south-1`. On a standard personal AWS account without sandbox OIDC restrictions, the same GitHub Actions workflow runs directly via `AWS_ROLE_ARN`.

## Deployment Steps (AWS CloudShell)

```bash
# 1. Clone the repository
git clone [https://github.com/Pushraj/terraform-aws-project03.git](https://github.com/Pushraj/terraform-aws-project03.git)
cd terraform-aws-project03

# 2. Install Terraform on Amazon Linux (CloudShell)
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo [https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo](https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo)
sudo yum -y install terraform
terraform -version

# 3. Initialize, validate, plan, and apply
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan

# 4. Inspect outputs and verify the live endpoint
terraform output
curl -I $(terraform output -raw application_url)
```

## Verification Summary (December 19, 2026)

`terraform apply tfplan` succeeded with **`Apply complete! Resources: 17 added, 0 changed, 0 destroyed.`**

| Output / Check | Verified Value |
| --- | --- |
| **Application URL** | `http://13.205.24.182` |
| **Elastic IP** | `13.205.24.182` |
| **EC2 Instance ID** | `i-02a8bf81390af0aa8` |
| **VPC ID** | `vpc-007058c45300d0712` |
| **Security Group ID** | `sg-09a21f00e0bc3b903` |
| **IAM Role Name** | `project03-prod-ec2-role` |
| **App S3 Bucket** | `guvipushparajs-app-bucket-project03` |
| **Remote State Object** | `s3://guvipushparajs-tfstate-project03/prod/terraform.tfstate` (`32.8 KB`, Standard) |
| **Web Verification** | Live Nginx page displaying **"Project-03 Deployed Successfully!"** |

## Cleanup

When finished reviewing or grading the lab environment, destroy the provisioned resources from CloudShell to avoid ongoing charges:

```bash
cd ~/terraform-aws-project03
terraform destroy
```

## Author

**Pushparaj S** (`Pushraj`) — HCL GUVI AI DevOps and Cloud Program
