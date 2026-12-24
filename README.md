# Project-03: Automated AWS Infrastructure with Terraform & GitHub Actions

Automated provisioning of AWS networking, compute, storage, and IAM resources in `ap-south-1` (Mumbai) using reusable Terraform modules, an S3 remote backend, and a GitHub Actions CI/CD pipeline with plan artifacts and a manual approval gate.

## Architecture & Repository Structure

```text
terraform-aws-project03/
├── .github/
│   └── workflows/
│       └── terraform.yml          # CI/CD workflow (fmt, init, validate, plan, manual approval, apply)
├── modules/
│   ├── networking/
│   │   ├── main.tf                # VPC, 2 public subnets, IGW, route table & associations, and SG
│   │   ├── outputs.tf
│   │   └── variables.tf
│   └── compute/
│       ├── main.tf                # EC2 web server, Elastic IP, IAM role & S3 bucket resources
│       ├── outputs.tf
│       ├── user_data.sh           # Installs and starts Nginx with the Project-03 landing page
│       └── variables.tf
├── .gitignore                     # Excludes .terraform/, *.tfstate, and local artifacts
├── backend.tf                     # S3 remote state backend configuration
├── main.tf                        # Root module calling networking and compute modules
├── outputs.tf                     # Exported deployment outputs (URL, EIP, bucket, IAM role)
├── providers.tf                   # AWS provider configuration (ap-south-1)
├── terraform.tfvars               # Environment input values
└── variables.tf                   # Root input definitions
```

### Core Resources Provisioned (17 Total)

- **Networking (`modules/networking`)**: Custom VPC, two public subnets, Internet Gateway, public route table with subnet associations, and a Security Group allowing HTTP on TCP port 80.
- **Compute & Storage (`modules/compute`)**: EC2 instance running Nginx via `user_data.sh`, Elastic IP attached to the instance, IAM role & instance profile, and an S3 bucket with versioning, AES-256 encryption, and public access protection.
- **Remote State (`backend.tf`)**: Terraform state stored remotely in Amazon S3 (`guvipushparajs-tfstate-project03`, key `prod/terraform.tfstate`) with versioning, encryption, public access block, and state locking (`*.tfstate` excluded from Git via `.gitignore`).

## CI/CD Pipeline (`.github/workflows/terraform.yml`)

A two-stage automated deployment workflow using keyless AWS OIDC authentication and a production manual approval gate:

1. **`Format, Init, Validate & Plan`**
   - Checks out code (`actions/checkout@v4`).
   - Authenticates to AWS using OIDC (`aws-actions/configure-aws-credentials@v4`) via the `AWS_ROLE_ARN` repository secret.
   - Installs Terraform (`hashicorp/setup-terraform@v3`).
   - Runs `terraform fmt -check`, `terraform init`, `terraform validate`, and `terraform plan -out=tfplan`.
   - Uploads the generated `tfplan` binary as a workflow artifact (`actions/upload-artifact@v4`).
2. **`Approval, Apply & Validate Infrastructure`**
   - Pauses at the manual approval gate configured on the GitHub `production` environment (`Waiting for review`).
   - Downloads the saved `tfplan` artifact (`actions/download-artifact@v4`), runs `terraform init`, executes `terraform apply -auto-approve tfplan`, prints `terraform output`, and validates the live HTTP `200` web server response.

### OIDC Setup Configured

- **AWS OIDC Provider**: `https://token.actions.githubusercontent.com` (audience: `sts.amazonaws.com`)
- **IAM Role**: `github-actions-terraform-project03` (`arn:aws:iam::124583201297:role/github-actions-terraform-project03`)
- **IAM Trust Policy (`sub` Claim)**: Scoped to GitHub's immutable repository OIDC format: `repo:Pushraj@47807711/terraform-aws-project03@1503062202:*`
- **GitHub Repository Secret**: `AWS_ROLE_ARN`
- **GitHub Environment**: `production` (with required reviewer deployment protection rule)

## Deployment Steps (GitHub Actions CI/CD)

1. Ensure the S3 remote state bucket (`guvipushparajs-tfstate-project03`) exists in `ap-south-1` with versioning, AES-256 encryption, and Block Public Access enabled.
2. Open the **Actions** tab in GitHub and select **Terraform AWS Infrastructure CI/CD**.
3. Click **Run workflow** on the `main` branch.
4. Once **`Format, Init, Validate & Plan`** completes and uploads the `tfplan` artifact, click **Review deployments** → select **`production`** → **Approve and deploy**.
5. Verify the **`Approval, Apply & Validate Infrastructure`** job completes `terraform apply`, prints `terraform output`, and passes live HTTP validation.

### Local / CloudShell CLI Execution (Optional)

```bash
# 1. Clone the repository
git clone [https://github.com/Pushraj/terraform-aws-project03.git](https://github.com/Pushraj/terraform-aws-project03.git)
cd terraform-aws-project03

# 2. Initialize, format, validate, and plan
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -out=tfplan

# 3. Apply and inspect outputs
terraform apply tfplan
terraform output
```

## Verification Summary (December 24, 2026)

GitHub Actions workflow `Terraform AWS Infrastructure CI/CD #3` succeeded end to end (`Status: Success`, `Total duration: 3m 41s`, `Artifacts: 1`).

| Output / Check | Verified Value |
| :--- | :--- |
| **CI/CD Workflow Run** | `Terraform AWS Infrastructure CI/CD #3` (`Success`, `3m 41s`) |
| **Manual Approval Gate** | `production` environment approved by `Pushraj` |
| **Application URL** | `http://13.232.84.247` |
| **Elastic IP** | `13.232.84.247` |
| **EC2 Instance ID** | `i-0f470b10a0bf8e486` |
| **VPC ID** | `vpc-012ff9afdac2e0bf5` |
| **IAM Role Name** | `project03-prod-ec2-role` |
| **App S3 Bucket** | `guvipushparajs-app-bucket-project03` |
| **Remote State Object** | `s3://guvipushparajs-tfstate-project03/prod/terraform.tfstate` (`33.2 KB`, Standard) |
| **Web Verification** | Live Nginx page displaying **"Project-03 Deployed Successfully!"** |

## Cleanup

When finished reviewing or grading the lab environment, destroy the provisioned resources to avoid ongoing charges:

```bash
cd ~/terraform-aws-project03
terraform destroy
```

## Author

**Pushparaj S** (`Pushraj`) — HCL GUVI AI DevOps and Cloud Program
