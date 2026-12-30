#!/bin/bash

# This test file is executed against a running container built from the
# 'zsh' Feature with its default options.
#
#    devcontainer features test --skip-scenarios -f zsh -i <base image> .

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# Link the data anchor to a throwaway workspace, independent of onCreateCommand.
WS="$(mktemp -d)"
git -C "$WS" init -q
/usr/local/share/zsh/init-data.sh "$WS"
export WS D=/mnt/zsh/data

# Persistent data
check "anchor points to the workspace" bash -c "[ \"\$(readlink \$D)\" = \"\$WS/.devcontainer/.persist/zsh-history\" ]"
check "data is writable and not tracked by git" bash -c "touch \$D/.w && [ -z \"\$(git -C \"\$WS\" status --porcelain)\" ]"

# zsh
check "zsh tools are installed" bash -c "command -v zsh && command -v starship && test -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh && test -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
check "managed block appears once" bash -c "[ \"\$(grep -c '# >>> zsh feature >>>' ~/.zshrc)\" -eq 1 ]"
# base:debian ships an oh-my-zsh ~/.zshrc; it must be kept, and syntax-highlighting must load after it
check "existing zshrc content is preserved" bash -c "grep -q 'oh-my-zsh' ~/.zshrc"
check "managed block is appended at the end" bash -c "[ \"\$(tail -n 1 ~/.zshrc)\" = '# <<< zsh feature <<<' ]"
check "history file points to the data dir" bash -c "grep -q 'HISTFILE=/mnt/zsh/data/.zsh_history' ~/.zshrc"
check "interactive zsh starts" bash -c "TERM=xterm-256color zsh -i -c 'exit 0'"

# Report result
reportResults
