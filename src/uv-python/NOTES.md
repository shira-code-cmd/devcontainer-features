## 含まれるもの

- uv（`/usr/local/bin`）。イメージに既にある場合は、それをそのまま使います
- uv で導入した Python（`/opt/python`）と、その仮想環境 `/opt/venv`
  - `PATH` の先頭に入るので、`python` / `pip` / `uv pip` はそのままこの環境を使います。`sudo` は不要です
  - `UV_PROJECT_ENVIRONMENT` も `/opt/venv` を指すため、`uv sync` / `uv run` はワークスペースに `.venv` を作りません
- VS Code の Python / Ruff 拡張と設定。既定のインタープリターは `/opt/venv/bin/python` です

対象は Debian / Ubuntu 系イメージです。Python 入りのイメージは不要で、`debian:trixie-slim` などで使えます。

## 依存パッケージ

Feature は Dockerfile の後に実行されるため、Dockerfile の中ではこの Python を使えません。パッケージは `postCreateCommand` で入れてください。

```jsonc
{
  "image": "debian:trixie-slim",
  "features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/uv-python:1": { "version": "3.14" }
  },
  "postCreateCommand": "uv pip install -r requirements.txt"
}
```

イメージに `/opt/venv` が既にある場合は、上書きせずにエラーで止まります。
