#!/bin/bash
set -e

echo "Activating feature 'opencode'"

USER_NAME="${_REMOTE_USER:-root}"
# _REMOTE_USER_HOME is resolved before any Feature runs, so it is empty when
# common-utils (dependsOn) has only just created the user. Look it up again.
USER_HOME="${_REMOTE_USER_HOME:-$(getent passwd "${USER_NAME}" | cut -d: -f6)}"
if [ -z "${USER_HOME}" ]; then
    echo "ERROR: could not find the home directory of '${USER_NAME}'." >&2
    exit 1
fi
USER_GROUP="$(id -gn "${USER_NAME}")"

# Persistent data lives in <workspace>/.devcontainer/.persist/opencode. The
# workspace is unknown at build time, so everything points at this anchor,
# which init-data.sh (onCreateCommand) links to the workspace directory.
DATA_ROOT="/mnt/opencode"
DATA_DIR="${DATA_ROOT}/data"

# The anchor directory must be writable by the remote user at runtime.
# updateRemoteUserUID may change the UID after build, so use the sticky bit.
mkdir -p "${DATA_ROOT}"
chmod 1777 "${DATA_ROOT}"

mkdir -p /usr/local/share/opencode
cat > /usr/local/share/opencode/init-data.sh <<EOF
#!/bin/bash
# Create <workspace>/.devcontainer/.persist/opencode and link ${DATA_DIR} to it.
# Lifecycle commands run in the workspace folder; an argument overrides it.
set -e

workspace="\${1:-\$PWD}"
persist="\${workspace}/.devcontainer/.persist"
data="\${persist}/opencode"

mkdir -p "\${data}"/config "\${data}"/data "\${data}"/state
chmod 700 "\${persist}"
# The directory ignores itself, so tokens and history are never committed.
# my-setup creates the same file; whichever runs first writes it.
if [ ! -f "\${persist}/.gitignore" ]; then
    printf '*\\n' > "\${persist}/.gitignore"
fi

ln -sfn "\${data}" "${DATA_DIR}"
EOF
chmod 755 /usr/local/share/opencode/init-data.sh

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

link_dir "${USER_HOME}/.config/opencode" "${DATA_DIR}/config"
link_dir "${USER_HOME}/.local/share/opencode" "${DATA_DIR}/data"
link_dir "${USER_HOME}/.local/state/opencode" "${DATA_DIR}/state"

# Make opencode available regardless of the shell's login configuration.
if [ -x "${USER_HOME}/.opencode/bin/opencode" ]; then
    ln -sf "${USER_HOME}/.opencode/bin/opencode" /usr/local/bin/opencode
fi
