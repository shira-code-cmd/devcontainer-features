#!/bin/bash

# This test file is executed against a running container built from the
# 'claude' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f claude -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# Link the data anchor to a throwaway workspace, independent of onCreateCommand.
WS="$(mktemp -d)"
git -C "$WS" init -q
/usr/local/share/claude/init-data.sh "$WS"
export WS D=/mnt/claude/data

check "anchor points to the workspace" bash -c "[ \"\$(readlink \$D)\" = \"\$WS/.devcontainer/.persist/claude\" ]"
check "~/.claude points to the data dir" bash -c "[ \"\$(readlink ~/.claude)\" = \$D ]"
check "CLAUDE_CONFIG_DIR is set" bash -c "[ \"\$CLAUDE_CONFIG_DIR\" = \$D ]"
check "data is writable and not tracked by git" bash -c "touch \$CLAUDE_CONFIG_DIR/.w ~/.claude/.w2 && [ -z \"\$(git -C \"\$WS\" status --porcelain)\" ]"
check "claude is available" bash -c "command -v claude"

# Report result
reportResults
