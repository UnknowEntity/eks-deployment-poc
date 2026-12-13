import json
import os
import re
import shutil
from pathlib import Path
from string import Template

import yaml
from dotenv import load_dotenv
from logger import logger

PROJECT_ROOT = Path(__file__).resolve().parent.parent
MODULES_DIR = PROJECT_ROOT / "modules"
PROJECT_CONFIG = PROJECT_ROOT / "config" / "project.config.yaml"
TEMPLATE_DIR = Path(__file__).resolve().parent / "templates"
APPLICATION_NAME = re.compile(r"[a-z0-9](?:[-a-z0-9]{0,61}[a-z0-9])?")

REQUIRED_ENV_VARS = [
    "PROVIDER_ASSUME_ROLE_ARN",
    "REGION",
    "AWS_PROFILE",
    "GITHUB_USERNAME",
    "GITHUB_USER_ID",
    "GITHUB_REPOSITORY",
    "GITHUB_REPOSITORY_ID",
]


def create_module(application_name: str) -> Path:
    """Create an application scaffold and return its path."""
    if not APPLICATION_NAME.fullmatch(application_name):
        raise ValueError(
            "Application name must be 1-63 lowercase letters, digits, or "
            "hyphens, and must start and end with a letter or digit."
        )

    env_file = PROJECT_ROOT / ".env"

    if not env_file.exists():
        logger.info(
            "Environment file not found, please create a .env file in the project root."
        )
        logger.info(
            "You can create one by copying the template.env file and filling in the required values."
        )
        raise FileNotFoundError(f"Environment file not found: {env_file}")

    load_dotenv(env_file)

    verify_env_variables(REQUIRED_ENV_VARS)

    env_vars = {var: os.getenv(var) for var in REQUIRED_ENV_VARS}

    logger.info("Environment variables: %s", env_vars)

    rendered_files = {}
    delete_files = []
    relative_path = Path("./metadata.yaml")
    content = (TEMPLATE_DIR / relative_path).read_text(encoding="utf-8")
    rendered_files[relative_path] = content.replace(
        "${application_name}", json.dumps(application_name)
    )

    rendered_files[Path("./terraform/terraform.tfvars")] = Template(
        (TEMPLATE_DIR / "terraform" / "terraform.tfvars_template").read_text(
            encoding="utf-8"
        )
    ).substitute(env_vars)
    delete_files.append(Path("./terraform/terraform.tfvars_template"))

    logger.info("Rendered files: %s", rendered_files)

    try:
        config = yaml.safe_load(PROJECT_CONFIG.read_text(encoding="utf-8"))
    except yaml.YAMLError as exc:
        raise ValueError(f"Invalid YAML in {PROJECT_CONFIG}: {exc}") from exc
    git_config = config.get("git") if isinstance(config, dict) else None

    deployment_path = Path("deployment") / "deployment.yaml"
    deployment = (TEMPLATE_DIR / deployment_path).read_text(encoding="utf-8")
    try:
        rendered_files[deployment_path] = Template(deployment).substitute(
            application_name=application_name,
            repo_url=git_config["repository_url"],
            target_revision=git_config["repository_target_revision"],
        )
    except (KeyError, ValueError) as exc:
        raise ValueError(
            f"Invalid placeholder in {deployment_path} template: {exc}"
        ) from exc

    MODULES_DIR.mkdir(parents=True, exist_ok=True)
    module_dir = MODULES_DIR / application_name
    shutil.copytree(TEMPLATE_DIR, module_dir, ignore=shutil.ignore_patterns(".gitkeep"))
    for relative_path, content in rendered_files.items():
        (module_dir / relative_path).write_text(content, encoding="utf-8")

    for file in delete_files:
        try:
            (module_dir / file).unlink()
        except FileNotFoundError:
            logger.warning("File not found for deletion: %s", module_dir / file)
    return module_dir


def verify_env_variables(required_vars: list[str]) -> None:
    """Verify that all required environment variables are set."""
    missing_vars = [var for var in required_vars if not os.getenv(var)]
    if missing_vars:
        raise OSError(
            f"Missing required environment variables: {', '.join(missing_vars)}"
        )
