#!/bin/bash

# This test file is executed against a running container built from the
# 'opencode' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f opencode -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# Link the data anchor to a throwaway workspace, independent of onCreateCommand.
WS="$(mktemp -d)"
git -C "$WS" init -q
/usr/local/share/opencode/init-data.sh "$WS"
export WS D=/mnt/opencode/data

check "anchor points to the workspace" bash -c "[ \"\$(readlink \$D)\" = \"\$WS/.devcontainer/.persist/opencode\" ]"
check "links point to the data dir" bash -c "[ \"\$(readlink ~/.config/opencode)\" = \$D/config ] && [ \"\$(readlink ~/.local/share/opencode)\" = \$D/data ] && [ \"\$(readlink ~/.local/state/opencode)\" = \$D/state ]"
check "data is writable and not tracked by git" bash -c "touch ~/.config/opencode/.w ~/.local/share/opencode/.w ~/.local/state/opencode/.w && [ -z \"\$(git -C \"\$WS\" status --porcelain)\" ]"
check "parent dirs are owned by the user" bash -c "[ -O ~/.local ] && [ -O ~/.local/share ] && [ -O ~/.local/state ] && [ -O ~/.config ]"
check "opencode is available" bash -c "command -v opencode"
check "opencode is v2 or later" bash -c "opencode --version | grep -Eq '(^|[^0-9.])([2-9]|[1-9][0-9]+)[.][0-9]'"

# Report result
reportResults
