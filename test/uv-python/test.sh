#!/bin/bash

# This test file is executed against a running container built from the
# 'uv-python' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f uv-python -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

check "uv is available" uv --version
check "python is the venv python" bash -c "[ \"\$(command -v python)\" = /opt/venv/bin/python ]"
check "python has the default version" bash -c "python --version | grep -F 'Python 3.14.'"
check "pip targets the venv" bash -c "pip --version | grep -F /opt/venv/"
check "uv pip can install without sudo" uv pip install iniconfig
check "pip can upgrade without sudo" pip install --force-reinstall iniconfig
check "installed package is importable" python -c "import iniconfig"

# uv run must use /opt/venv and must not create .venv in the project.
PROJECT="$(mktemp -d)"
export PROJECT
printf '[project]\nname = "t"\nversion = "0"\nrequires-python = ">=3.12"\n' > "$PROJECT/pyproject.toml"
check "uv run uses the venv" bash -c "cd \$PROJECT && [ \"\$(uv run python -c 'import sys; print(sys.prefix)')\" = /opt/venv ] && [ ! -e .venv ]"

# Report result
reportResults
