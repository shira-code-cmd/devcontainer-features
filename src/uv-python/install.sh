#!/bin/bash
set -e

echo "Activating feature 'uv-python'"

USER_NAME="${_REMOTE_USER:-root}"

PYTHON_VERSION="${VERSION:-3.14}"
UV_VERSION="${UVVERSION:-latest}"

# Keep in sync with containerEnv in devcontainer-feature.json.
VENV_DIR="/opt/venv"
PYTHON_DIR="/opt/python"
VENV_GROUP="uv-python"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "uv-python only supports Debian/Ubuntu-based images (apt-get not found)." >&2
    exit 1
fi

# Never replace an environment that the image already provides.
if [ -e "${VENV_DIR}" ]; then
    echo "ERROR: ${VENV_DIR} already exists." >&2
    echo "Remove it from the image (e.g. the Dockerfile) so this Feature can create it." >&2
    exit 1
fi

# ---- uv ----

if ! command -v uv >/dev/null 2>&1; then
    if ! command -v curl >/dev/null 2>&1 || [ ! -f /etc/ssl/certs/ca-certificates.crt ]; then
        apt-get update
        DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends curl ca-certificates
        rm -rf /var/lib/apt/lists/*
    fi

    if [ "${UV_VERSION}" = "latest" ]; then
        uv_url="https://astral.sh/uv/install.sh"
    else
        uv_url="https://astral.sh/uv/${UV_VERSION}/install.sh"
    fi
    uv_installer="$(mktemp)"
    curl -fsSL "${uv_url}" -o "${uv_installer}"
    UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh "${uv_installer}"
    rm -f "${uv_installer}"
fi

# ---- Python ----

# --seed adds pip, so plain `pip install` also targets this environment.
UV_PYTHON_INSTALL_DIR="${PYTHON_DIR}" uv --no-cache venv \
    --managed-python --python "${PYTHON_VERSION}" --seed "${VENV_DIR}"

# The remote user must be able to install packages. updateRemoteUserUID may
# change the UID after build, so grant access by group instead of ownership.
if ! getent group "${VENV_GROUP}" >/dev/null; then
    groupadd --system "${VENV_GROUP}"
fi
if [ "${USER_NAME}" != "root" ]; then
    usermod -aG "${VENV_GROUP}" "${USER_NAME}"
fi
chgrp -R "${VENV_GROUP}" "${VENV_DIR}"
chmod -R g+rwX "${VENV_DIR}"
find "${VENV_DIR}" -type d -exec chmod g+s {} +
