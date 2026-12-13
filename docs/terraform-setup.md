# Terraform Setup

This guide uses the root `terraform/` configuration to create and manage
project-wide infrastructure, including EKS. Service-specific resources are
managed from `modules/<service>/terraform/`; reusable Terraform components live
in `terraform-modules/`.

The root configuration reads project settings from
[`config/project.config.yaml`](../config/project.config.yaml). Fill in its
placeholder values before running Terraform.

## Prerequisites

- Terraform 1.2 or later.
- AWS CLI configured with credentials that can assume the IAM role specified
  by `provider_assume_role_arn`.
- An AWS CLI profile for EKS authentication, as set by `aws_profile`.
- The role must have the AWS permissions required to create and manage the
  infrastructure in this configuration.

Terraform creates a VPC with a NAT Gateway, an EKS cluster and managed node
group, and the controller's Pod Identity resources. These resources can incur
AWS charges.

## Configure Terraform variables

From the repository root, enter the Terraform directory and copy the example
variables file:

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

In PowerShell, the copy command is:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and replace the placeholders:

- `admin_cidrs`: the public IPv4 CIDR range allowed to reach the EKS API, usually
  your current public IP with a `/32` suffix.
- `provider_assume_role_arn`: the ARN of the IAM role Terraform should assume.
- `aws_profile`: the AWS CLI profile used by the Kubernetes and Helm providers
  to obtain EKS authentication tokens.

The region defaults to `ap-southeast-1`; change it in `terraform/variables.tf`
if needed. The variables file is gitignored because it can contain sensitive
account configuration. Keep it, Terraform state, and saved plan files private.

## Standard Terraform workflow

Run this workflow from the directory of the Terraform stack you are changing.
Review the plan carefully before applying it.

1. Initialize providers and modules:

   ```bash
   terraform init
   ```

2. Check the configuration is valid:

   ```bash
   terraform validate
   ```

3. Save a plan:

   ```bash
   terraform plan -out=tfplan
   ```

4. Export the plan as plain text for review:

   ```bash
   terraform show -no-color tfplan > tfplan.txt
   ```

5. Review `tfplan.txt` manually. Confirm it targets the intended AWS account and
   region, and that nothing is replaced or destroyed unexpectedly.
6. Apply exactly the plan you reviewed:

   ```bash
   terraform apply tfplan
   ```

7. Format the Terraform files:

   ```bash
   terraform fmt
   ```

`tfplan` and `tfplan.txt` are gitignored but can contain sensitive values. Do not
share them, and delete them once the plan has been applied. If the configuration
changes after planning, create a new plan instead of applying the old one.

## Connect to the cluster

Set up `kubectl` access using the cluster name from
`config/project.config.yaml` and the AWS settings from `terraform.tfvars`:

```bash
aws eks update-kubeconfig \
  --region <region> \
  --name <cluster-name> \
  --profile <aws_profile> \
  --role-arn <provider_assume_role_arn>
```

Replace the placeholders with the cluster name from
`config/project.config.yaml` and the AWS settings from `terraform.tfvars`, then
verify access:

```bash
kubectl get nodes
```

Services are deployed through their Argo CD definition in
`modules/<service>/deployment/deployment.yaml` and Helm chart under
`modules/<service>/deployment/helm/`.

## Cleanup with Terraform destroy

Before destroying the infrastructure, delete any application
`LoadBalancer` Services and wait until their AWS load balancers have been
removed. Follow the [cleanup checks](setup-and-cleanup.md#cleanup-checks).
A remaining load balancer can block or stall cleanup of dependent networking
resources.

From the `terraform/` directory, follow the same
[standard workflow](#standard-terraform-workflow), using a destroy plan, and
review what Terraform will remove:

```bash
terraform plan -destroy -out=tfplan
terraform show -no-color tfplan > tfplan.txt
```

If the plan is expected, destroy the Terraform-managed infrastructure:

```bash
terraform apply tfplan
```

Review the plan before applying. This removes the resources managed by the
root Terraform stack. Destroy service-specific stacks separately when their
resources are no longer needed. Run the [cleanup checks](setup-and-cleanup.md)
afterward and review any AWS resources that remain.
