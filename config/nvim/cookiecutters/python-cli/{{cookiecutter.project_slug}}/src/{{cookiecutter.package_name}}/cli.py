"""Command-line entry point."""

import sys


def greeting(name: str) -> str:
    """Builds the greeting shown for `name`."""
    return f"Hello from {name}"


def main(arguments: list[str] | None = None) -> int:
    """Runs the program and returns its exit code."""
    arguments = sys.argv[1:] if arguments is None else arguments
    if arguments:
        print(f"unexpected arguments: {' '.join(arguments)}", file=sys.stderr)
        return 2
    print(greeting("{{ cookiecutter.project_slug }}"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
