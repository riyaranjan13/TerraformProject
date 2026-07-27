# Highly Available AWS Web Application with Terraform

A resume-ready Infrastructure as Code project that deploys a small web application on AWS using Terraform. The design places an internet-facing Application Load Balancer in public subnets and EC2 web servers in private subnets across two Availability Zones.

## Architecture

```mermaid
flowchart TD
    U[Users] --> ALB[Application Load Balancer]
    ALB --> A[EC2 / AZ 1]
    ALB --> B[EC2 / AZ 2]
    A & B --> NAT[NAT Gateway]
    NAT --> IGW[Internet Gateway]
```

## AWS resources

- VPC spanning two Availability Zones
- Two public and two private subnets
- Internet Gateway, route tables, Elastic IP and NAT Gateway
- Application Load Balancer, listener and health-checked target group
- EC2 Launch Template and Auto Scaling group
- Target-tracking scaling policy at 60% average CPU
- Security groups allowing ALB-to-EC2 traffic only
- IAM role for Session Manager access—no inbound SSH port or key pair
- Latest official Ubuntu Server 24.04 LTS AMI resolved dynamically from Canonical
- NGINX web application installed using launch-template user data

The Ubuntu AMI is selected dynamically for the configured AWS Region, so the
configuration does not depend on a hardcoded, Region-specific AMI ID.

## Prerequisites

1. An AWS account with permission to create the resources above.
2. Terraform 1.6 or newer.
3. AWS CLI configured locally. Do not commit access keys.

```bash
aws configure
aws sts get-caller-identity
terraform version
```

For short-lived credentials, prefer AWS IAM Identity Center and `aws sso login`.

## Deploy step by step

### 1. Clone and configure

```bash
git clone https://github.com/YOUR_USERNAME/terraform-aws-webapp.git
cd terraform-aws-webapp
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` if you want a different region, name, instance type or capacity.

### 2. Initialize and check the code

```bash
terraform init
terraform fmt -check -recursive
terraform validate
```

### 3. Review the execution plan

```bash
terraform plan -out=tfplan
```

Read the plan before applying it. Terraform will create chargeable AWS resources, especially the NAT Gateway and ALB.

### 4. Provision AWS infrastructure

```bash
terraform apply tfplan
```

Provisioning can take several minutes while the load balancer and instances become healthy.

### 5. Open and verify the application

```bash
terraform output -raw application_url
```

Open that URL in a browser. In the AWS console, also verify:

- EC2 > Target Groups > Targets shows two `healthy` targets.
- EC2 > Auto Scaling Groups shows instances across two AZs.
- The instances have private IP addresses and no inbound SSH rule.

Optional CLI checks:

```bash
curl "$(terraform output -raw application_url)"
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names resume-webapp-dev-asg
```

### 6. Demonstrate self-healing

Terminate one instance from the Auto Scaling group in the AWS console. The group launches a replacement and the ALB continues routing traffic to healthy targets. Capture screenshots for the GitHub repository without exposing account IDs or credentials.

### 7. Destroy resources after the demo

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

Confirm that the NAT Gateway, load balancer, EC2 instances and Elastic IP were removed to avoid ongoing cost.

## Optional remote state

For team-style state management, create a versioned, encrypted S3 bucket and a DynamoDB lock table. Then rename `backend.tf.example` to `backend.tf`, copy `backend.hcl.example` to an ignored `backend.hcl`, replace its values, and run:

```bash
terraform init -backend-config=backend.hcl -migrate-state
```

Never commit state files: they can contain sensitive data.

## Publish to GitHub

Create an empty repository named `terraform-aws-webapp`, then run:

```bash
git init
git add .
git commit -m "Build highly available AWS web infrastructure with Terraform"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/terraform-aws-webapp.git
git push -u origin main
```

Use a GitHub personal access token or SSH key; GitHub does not accept account passwords for Git operations.

## Production improvements

- Add ACM and an HTTPS listener; redirect HTTP to HTTPS.
- Use Route 53 for a custom domain.
- Use one NAT Gateway per AZ or VPC endpoints for higher resilience/lower data cost.
- Store the application artifact in S3/ECR and deploy it through CI/CD.
- Add CloudWatch alarms, centralized logs, AWS WAF and automated Terraform checks.
- Pin provider versions through the committed dependency lock file after initialization.

## Resume description

**AWS Infrastructure Automation with Terraform** — Designed and provisioned a highly available AWS web application across two Availability Zones using reusable Terraform configuration. Implemented VPC networking, public/private subnets, ALB health checks, EC2 Auto Scaling, IAM-based Session Manager access, security-group isolation and automated NGINX bootstrapping. Managed configuration through variables and outputs and documented validation, self-healing and teardown procedures.

## Cost note

This lab is not free-tier-only. NAT Gateway, ALB, public IPv4 addresses and EC2 can incur charges. Deploy it for the demonstration, capture evidence, and destroy it afterward.
