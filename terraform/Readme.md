# Terraform Setup of VMs for the Kubernetes cluster

## Introduction

Here is a step-by-step manual on how to use the Terraform manifests found in the repository

## Prerequisites

- AWS account with appropriate permissions to create resources (EC2, VPC, Security Groups, S3, DynamoDB)
- AWS CLI installed and configured
- Terraform installed (version compatible with the manifests)
- Git installed to clone the repository
- Basic knowledge of Terraform and AWS

---

## Step 0: Clone the Repository

```bash
git clone https://github.com/tbzdevops/tag17_kubernetes_terraform_ansible.git
cd tag17_kubernetes_terraform_ansible/terraform
```
## Step 1: 

Set the credentials in your `~/.aws/credentials` file.
---

## Step 2: Prepare Backend Configuration

Terraform state is stored remotely using an S3 bucket with S3 native locking (`use_lockfile = true`, no DynamoDB table required).

1. **Create an S3 Bucket** in your AWS account to store the Terraform state.

2. **Update the backend configuration file** `backend.conf` with your S3 bucket name and region.

Example `backend.conf`:

```hcl
region = "us-east-1"
bucket = "your-terraform-state-bucket"
```

---

## Step 3: Configure Terraform Variables

Edit the `terraform.tfvars` file to customize your infrastructure deployment.

Key variables include:

- `master_count` – Gesamtanzahl der Kubernetes Master Nodes (initialer Master + beitretende Master)
- `join_worker_count` – Number of Kubernetes worker nodes
- Other AWS resource parameters as needed

Example:

```hcl
master_count = 3
join_worker_count = 2
```

---

## Step 4: Initialize Terraform

Run Terraform initialization to set up the backend and download providers:

```bash
terraform init -backend-config=backend.conf
```

---

## Step 5: Review the Terraform Plan

Generate and review the execution plan to see what resources will be created:

```bash
terraform plan
```

---

## Step 6: Apply the Terraform Configuration

Apply the planned changes to create the infrastructure:

```bash
terraform apply 
```

Confirm the apply when prompted.

---

## Step 7: Verify Infrastructure

Once Terraform completes, verify that the relevant AWS resources are created:

- EC2 instances for Kubernetes nodes
- VPC, subnets, security groups
- S3 bucket with Terraform state
- DynamoDB table for locking

---

## Step 8: Next Steps

After infrastructure is provisioned, proceed with configuring the Kubernetes cluster using the [Ansible manifest](../ansible/) provided in the repository.

---

## Additional Tips

- To destroy the infrastructure when no longer needed:

```bash
terraform destroy
```
