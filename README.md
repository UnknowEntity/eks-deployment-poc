# Learning EKS

This repository is a hands-on exercise for setting up an Amazon EKS environment
and deploying the `hello-world-go` application.

## Prerequisites

Install the tools used to develop and deploy services:

- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [Kubernetes tools](https://kubernetes.io/docs/tasks/tools/)
- [Helm](https://helm.sh/docs/intro/install/)
- [Terraform](https://developer.hashicorp.com/terraform/install)
- [Python 3.13+](https://www.python.org/downloads/) and
  [uv](https://docs.astral.sh/uv/) for the tooling CLI

Install a container tool to build and push the application image. Choose one:

- [Docker Engine](https://docs.docker.com/engine/install/)
- [Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/) (optional)
- [Podman Desktop](https://podman-desktop.io/docs/installation)

## Creating a service

Create a new service from the repository's tooling CLI:

```bash
cd tooling
uv sync
uv run python main.py init <service-name>
```

The CLI creates the service under `modules/<service-name>`. See the
[tooling guide](tooling/README.md) for configuration requirements.
The [`hello-world` module](modules/hello-world/) is an example you can use as
a reference.

Each service has three main folders, all identified by its `metadata.yaml`:

- `src/` contains the service code and `Dockerfile` used to package it.
- `deployment/` contains the Argo CD deployment definition and `helm/`
  configuration.
- `terraform/` declares service-specific resources, such as S3 buckets or SES
  configuration.

`metadata.yaml` is the single source of truth for service identity across these
folders.

### Using Podman Desktop and Podman in WSL

To use Podman in both Windows and WSL with Podman Desktop, install and configure
`podman-remote`.

In Windows, run:

```powershell
podman version
```

This installs or updates the corresponding `podman-remote` version and verifies
that it is configured.

In WSL, download and install the matching remote client:

```bash
# Download and extract the podman-remote binary for WSL
curl -L https://github.com/containers/podman/releases/download/<version>/podman-remote-static-linux_amd64.tar.gz -o /tmp/podman.tar.gz

# Unpack the downloaded tarball
tar -xzf /tmp/podman.tar.gz -C /tmp

# Install it in a directory on PATH
sudo mv /tmp/bin/podman-remote-static-linux_amd64 /usr/local/bin/podman
sudo chmod +x /usr/local/bin/podman

# Verify the installation
podman version
```

## Infrastructure

- The root [`terraform/`](terraform/) configuration manages project-wide
  application infrastructure, such as the EKS cluster.
- [`terraform-modules/`](terraform-modules/) contains reusable Terraform
  modules that services can use to declare resources consistently and
  reliably.

See the [Terraform setup guide](docs/terraform-setup.md).

## TODO

- Add reusable GitHub Actions workflows to run `terraform fmt`, package each
  service with Docker, push the image to its ECR repository, and write the new
  image reference to a Helm values file.
- Use a YAML template and reusable Terraform local-file module to generate a
  resource inventory containing resource names and ARNs for services to
  reference when requesting permissions in their own Terraform. Include each
  service's ECR details so its workflow can push images and update the Helm
  values file.
  For example, a service could reference another service's SQS queue ARN to
  request `sqs:SendMessage` permission, allowing it to send messages for the
  owning service to consume and process.
