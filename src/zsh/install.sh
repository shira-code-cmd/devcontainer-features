#!/bin/bash
set -e

echo "Activating feature 'zsh'"

USER_NAME="${_REMOTE_USER:-root}"
# _REMOTE_USER_HOME is resolved before any Feature runs, so it is empty when
# common-utils (dependsOn) has only just created the user. Look it up again.
USER_HOME="${_REMOTE_USER_HOME:-$(getent passwd "${USER_NAME}" | cut -d: -f6)}"
if [ -z "${USER_HOME}" ]; then
    echo "ERROR: could not find the home directory of '${USER_NAME}'." >&2
    exit 1
fi
USER_GROUP="$(id -gn "${USER_NAME}")"

STARSHIP="${STARSHIP:-true}"
AUTOSUGGESTIONS="${AUTOSUGGESTIONS:-true}"
SYNTAX_HIGHLIGHTING="${SYNTAXHIGHLIGHTING:-true}"
PERSIST_HISTORY="${PERSISTHISTORY:-true}"

# Persistent data lives in <workspace>/.devcontainer/.persist/zsh-history. The
# workspace is unknown at build time, so everything points at this anchor,
# which init-data.sh (onCreateCommand) links to the workspace directory.
DATA_ROOT="/mnt/zsh"
DATA_DIR="${DATA_ROOT}/data"

AUTOSUGGESTIONS_FILE="/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
SYNTAX_HIGHLIGHTING_FILE="/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "The zsh Feature only supports Debian/Ubuntu-based images (apt-get not found)." >&2
    exit 1
fi

packages=()

if ! command -v zsh >/dev/null 2>&1; then
    packages+=(zsh)
fi

if [ "${AUTOSUGGESTIONS}" = "true" ] && [ ! -f "${AUTOSUGGESTIONS_FILE}" ]; then
    packages+=(zsh-autosuggestions)
fi

if [ "${SYNTAX_HIGHLIGHTING}" = "true" ] && [ ! -f "${SYNTAX_HIGHLIGHTING_FILE}" ]; then
    packages+=(zsh-syntax-highlighting)
fi

if [ "${STARSHIP}" = "true" ] && ! command -v starship >/dev/null 2>&1; then
    packages+=(curl ca-certificates)
fi

if [ ${#packages[@]} -gt 0 ]; then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${packages[@]}"
    rm -rf /var/lib/apt/lists/*
fi

if [ "${STARSHIP}" = "true" ] && ! command -v starship >/dev/null 2>&1; then
    starship_installer="$(mktemp)"
    curl -fsSL https://starship.rs/install.sh -o "${starship_installer}"
    sh "${starship_installer}" --yes --bin-dir /usr/local/bin
    rm -f "${starship_installer}"
fi

if [ "${AUTOSUGGESTIONS}" = "true" ] && [ ! -f "${AUTOSUGGESTIONS_FILE}" ]; then
    echo "ERROR: ${AUTOSUGGESTIONS_FILE} was not installed." >&2
    exit 1
fi

if [ "${SYNTAX_HIGHLIGHTING}" = "true" ] && [ ! -f "${SYNTAX_HIGHLIGHTING_FILE}" ]; then
    echo "ERROR: ${SYNTAX_HIGHLIGHTING_FILE} was not installed." >&2
    exit 1
fi

ZSHRC="${USER_HOME}/.zshrc"

# Replace a previously managed block so re-running the Feature is idempotent.
if [ -f "${ZSHRC}" ] && grep -qF '# >>> zsh feature >>>' "${ZSHRC}"; then
    sed -i '/^# >>> zsh feature >>>$/,/^# <<< zsh feature <<<$/d' "${ZSHRC}"
fi

touch "${ZSHRC}"

# Do not glue the managed block onto the last line of an existing file.
if [ -s "${ZSHRC}" ] && [ -n "$(tail -c 1 "${ZSHRC}")" ]; then
    printf '\n' >> "${ZSHRC}"
fi

{
    echo '# >>> zsh feature >>>'
    if [ "${PERSIST_HISTORY}" = "true" ]; then
        echo "HISTFILE=${DATA_DIR}/.zsh_history"
        echo 'HISTSIZE=10000'
        echo 'SAVEHIST=10000'
        echo 'setopt SHARE_HISTORY'
        echo 'setopt HIST_IGNORE_ALL_DUPS'
        echo 'setopt HIST_IGNORE_SPACE'
        echo 'setopt HIST_REDUCE_BLANKS'
    fi
    echo 'autoload -Uz compinit && compinit'
    if [ "${AUTOSUGGESTIONS}" = "true" ]; then
        printf '[ -f %s ] && source %s\n' "${AUTOSUGGESTIONS_FILE}" "${AUTOSUGGESTIONS_FILE}"
    fi
    if [ "${STARSHIP}" = "true" ]; then
        echo 'if command -v starship >/dev/null 2>&1; then'
        echo '  eval "$(starship init zsh)"'
        echo 'fi'
    fi
    if [ "${SYNTAX_HIGHLIGHTING}" = "true" ]; then
        printf '[ -f %s ] && source %s\n' "${SYNTAX_HIGHLIGHTING_FILE}" "${SYNTAX_HIGHLIGHTING_FILE}"
    fi
    echo '# <<< zsh feature <<<'
} >> "${ZSHRC}"

chown "${USER_NAME}:${USER_GROUP}" "${ZSHRC}"

# ---- persistent data (workspace) ----

# The anchor directory must be writable by the remote user at runtime.
# updateRemoteUserUID may change the UID after build, so use the sticky bit.
mkdir -p "${DATA_ROOT}"
chmod 1777 "${DATA_ROOT}"

mkdir -p /usr/local/share/zsh
cat > /usr/local/share/zsh/init-data.sh <<EOF
#!/bin/bash
# Create <workspace>/.devcontainer/.persist/zsh-history and link ${DATA_DIR} to it.
# Lifecycle commands run in the workspace folder; an argument overrides it.
set -e

workspace="\${1:-\$PWD}"
persist="\${workspace}/.devcontainer/.persist"
data="\${persist}/zsh-history"

mkdir -p "\${data}"
chmod 700 "\${persist}"
# The directory ignores itself, so tokens and history are never committed.
# The other Features create the same file; whichever runs first writes it.
if [ ! -f "\${persist}/.gitignore" ]; then
    printf '*\\n' > "\${persist}/.gitignore"
fi

ln -sfn "\${data}" "${DATA_DIR}"
EOF
chmod 755 /usr/local/share/zsh/init-data.sh
