import click
from init import create_module


@click.group(help="Tooling CLI for managing application modules")
def main():
    print("Hello from tooling!")


@main.command("init", help="Initialize a new application module")
@click.argument("application_name", help="Name of the application to initialize")
def init_module(application_name: str):
    module_dir = create_module(application_name)
    print(f"Created module at {module_dir}")


if __name__ == "__main__":
    main()
