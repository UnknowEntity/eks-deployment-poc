# Cleanup Checks

Use the [Terraform setup guide](terraform-setup.md) to plan and destroy
Terraform-managed infrastructure. Service-specific resources are managed from
each service's `modules/<service>/terraform/` directory. After teardown, use
these checks to identify AWS resources that remain and may still incur charges.

Review resources after cleanup and remove any that remain to avoid ongoing AWS
charges. Set `<region>` to the AWS region used by the cluster.

Check for running EC2 instances:

```bash
aws ec2 describe-instances \
  --region <region> \
  --filters Name=instance-state-name,Values=running
```

Check for load balancers:

```bash
aws elbv2 describe-load-balancers \
  --region <region>
```

Check for NAT Gateways:

```bash
aws ec2 describe-nat-gateways \
  --region <region>
```

Check for remaining EKS clusters:

```bash
aws eks list-clusters \
  --region <region>
```

Check for ECR repositories and confirm whether each is still needed before
removing it:

```bash
aws ecr describe-repositories \
  --region <region>
```

## Remove LoadBalancer Services before deleting the cluster

Before deleting an EKS cluster, find and remove every Kubernetes Service with
`type: LoadBalancer`. Each Service may own an AWS load balancer, such as an NLB.
Deleting the cluster while a load balancer still exists can leave dependent
resources behind or cause cleanup of the cluster's subnets, VPC, or
CloudFormation resources to fail or become stuck.

List Services in every namespace:

```bash
kubectl get svc -A
```

Delete each Service whose type is `LoadBalancer`:

```bash
kubectl delete svc <service-name> -n <namespace>
```

Wait for AWS to remove the associated load balancer, then check again:

```bash
aws elbv2 describe-load-balancers \
  --region <region> \
  --query 'LoadBalancers[].LoadBalancerName' \
  --output table
```

Do not proceed with cluster or VPC teardown until the load balancer is gone.
Load balancer deletion can take time; if it remains, continue investigating
and wait for the Kubernetes Service and AWS load balancer cleanup to finish.

The dependency to keep in mind is:

```text
Kubernetes Service (type: LoadBalancer)
  |
  v
AWS Load Balancer
  |
  v
VPC Subnets
  |
  v
VPC
```

After resources have finished deleting, run the checks above again and review
any remaining resources.
