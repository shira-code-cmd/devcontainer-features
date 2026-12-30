#!/bin/bash

# This test file is executed against a running container built from the
# 'node-dev' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f node-dev -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

check "node and npm are available" bash -c "node --version && npm --version"

# Report result
reportResults
