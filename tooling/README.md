# Service scaffold CLI

From the repository root, install the tooling dependencies and initialize a
service:

```bash
cd tooling
uv sync
uv run python main.py init <application-name>
```

The name must contain 1-63 lowercase letters, digits, or hyphens, and start and
end with a letter or digit. The CLI creates the service under
`modules/<application-name>` and will not overwrite an existing module.

Before running the command, copy `example.env` to `.env` at the repository root
and fill in its AWS and GitHub values. Set `git.repository_url` and
`git.repository_target_revision` in `config/project.config.yaml`.

The scaffold is copied from `tooling/templates` and contains:

- `metadata.yaml`, the service identity metadata;
- `src/Dockerfile`;
- `deployment/deployment.yaml` and `deployment/helm/`;
- `terraform/` configuration, including a generated `terraform.tfvars`.

The CLI fills the service name into `metadata.yaml` and the Argo CD deployment
definition, and uses the root project configuration for the repository URL and
target revision. Environment values are written into the generated Terraform
variables file; keep that file private.
