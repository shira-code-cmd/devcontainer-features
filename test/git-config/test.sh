#!/bin/bash

# This test file is executed against a running container built from the
# 'git-config' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f git-config -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# Link the data anchor to a throwaway workspace, independent of onCreateCommand.
WS="$(mktemp -d)"
git -C "$WS" init -q
/usr/local/share/git-config/init-data.sh "$WS"
export WS D=/mnt/git-config/data

# Persistent data
check "anchor points to the workspace" bash -c "[ \"\$(readlink \$D)\" = \"\$WS/.devcontainer/.persist/gh\" ]"
check "gh config links to the data dir" bash -c "[ \"\$(readlink ~/.config/gh)\" = \$D ]"
check "data is writable and not tracked by git" bash -c "touch ~/.config/gh/hosts.yml && [ -z \"\$(git -C \"\$WS\" status --porcelain)\" ]"

# git / gh
check "git and gh are available" bash -c "command -v git && command -v gh"
check "credential helpers are configured" bash -c "git config --global --get-all credential.https://github.com.helper | grep -qF '!gh auth git-credential' && git config --global --get-all credential.https://gist.github.com.helper | grep -qF '!gh auth git-credential'"

# Report result
reportResults
