#!/bin/bash
set -e

echo "Activating feature 'git-config'"

USER_NAME="${_REMOTE_USER:-root}"
# _REMOTE_USER_HOME is resolved before any Feature runs, so it is empty when
# common-utils (dependsOn) has only just created the user. Look it up again.
USER_HOME="${_REMOTE_USER_HOME:-$(getent passwd "${USER_NAME}" | cut -d: -f6)}"
if [ -z "${USER_HOME}" ]; then
    echo "ERROR: could not find the home directory of '${USER_NAME}'." >&2
    exit 1
fi
USER_GROUP="$(id -gn "${USER_NAME}")"

GIT_USER_NAME="${GITUSERNAME:-}"
GIT_USER_EMAIL="${GITUSEREMAIL:-}"

# Persistent data lives in <workspace>/.devcontainer/.persist/gh. The
# workspace is unknown at build time, so everything points at this anchor,
# which init-data.sh (onCreateCommand) links to the workspace directory.
DATA_ROOT="/mnt/git-config"
DATA_DIR="${DATA_ROOT}/data"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "The git-config Feature only supports Debian/Ubuntu-based images (apt-get not found)." >&2
    exit 1
fi

# git is not included in some minimal images (e.g. debian:latest).
if ! command -v git >/dev/null 2>&1; then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git
    rm -rf /var/lib/apt/lists/*
fi

git_config_global() {
    HOME="${USER_HOME}" git config --global "$@"
}

if [ -n "${GIT_USER_NAME}" ]; then
    git_config_global user.name "${GIT_USER_NAME}"
fi

if [ -n "${GIT_USER_EMAIL}" ]; then
    git_config_global user.email "${GIT_USER_EMAIL}"
fi

# Same credential helper configuration as `gh auth setup-git`.
# The empty value first resets any inherited helpers for the host.
setup_credential_helper() {
    local host="$1"
    local key="credential.https://${host}.helper"

    git_config_global --unset-all "${key}" >/dev/null 2>&1 || true
    git_config_global --add "${key}" ""
    git_config_global --add "${key}" "!gh auth git-credential"
}

setup_credential_helper github.com
setup_credential_helper gist.github.com

if [ -f "${USER_HOME}/.gitconfig" ]; then
    chown "${USER_NAME}:${USER_GROUP}" "${USER_HOME}/.gitconfig"
fi

# ---- persistent data (workspace) ----

# The anchor directory must be writable by the remote user at runtime.
# updateRemoteUserUID may change the UID after build, so use the sticky bit.
mkdir -p "${DATA_ROOT}"
chmod 1777 "${DATA_ROOT}"

mkdir -p /usr/local/share/git-config
cat > /usr/local/share/git-config/init-data.sh <<EOF
#!/bin/bash
# Create <workspace>/.devcontainer/.persist/gh and link ${DATA_DIR} to it.
# Lifecycle commands run in the workspace folder; an argument overrides it.
set -e

workspace="\${1:-\$PWD}"
persist="\${workspace}/.devcontainer/.persist"
data="\${persist}/gh"

mkdir -p "\${data}"
chmod 700 "\${persist}"
# The directory ignores itself, so tokens and history are never committed.
# The other Features create the same file; whichever runs first writes it.
if [ ! -f "\${persist}/.gitignore" ]; then
    printf '*\\n' > "\${persist}/.gitignore"
fi

ln -sfn "\${data}" "${DATA_DIR}"
EOF
chmod 755 /usr/local/share/git-config/init-data.sh

link_dir() {
    local link="$1"
    local target="$2"

    if [ -L "$link" ]; then
        rm -f "$link"
    elif [ -e "$link" ]; then
        # Only replace an empty directory. Never delete existing data.
        if [ -d "$link" ] && [ -z "$(ls -A "$link" 2>/dev/null)" ]; then
            rm -rf "$link"
        else
            echo "ERROR: ${link} already exists and is not empty." >&2
            echo "Remove it and rebuild so the persistent data directory can be used." >&2
            exit 1
        fi
    fi

    # Create missing parents (e.g. ~/.local/share) owned by the user, not root.
    local dir
    dir="$(dirname "$link")"
    local missing=()
    while [ ! -d "$dir" ]; do
        missing+=("$dir")
        dir="$(dirname "$dir")"
    done
    if [ ${#missing[@]} -gt 0 ]; then
        mkdir -p "${missing[0]}"
        chown "${USER_NAME}:${USER_GROUP}" "${missing[@]}"
    fi
    ln -s "$target" "$link"
    chown -h "${USER_NAME}:${USER_GROUP}" "$link"
}

link_dir "${USER_HOME}/.config/gh" "${DATA_DIR}"
