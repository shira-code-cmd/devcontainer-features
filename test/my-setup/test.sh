#!/bin/bash

# This test file is executed against a running container built from the
# 'my-setup' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f my-setup -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# my-setup itself only carries VS Code settings; common-utils provides the user tools.
check "common-utils is installed" bash -c "command -v sudo && command -v curl"

# Report result
reportResults
