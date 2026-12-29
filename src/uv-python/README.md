
# uv + Python (uv-python)

uv と、uv で導入した Python の仮想環境（/opt/venv）、VS Code の Python 拡張・設定

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/uv-python:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | 導入する Python のバージョン（uv python install に渡せる形式。例: 3.14、3.13.5） | string | 3.14 |
| uvVersion | 導入する uv のバージョン（イメージに uv が既にある場合は、それをそのまま使う） | string | latest |
| playwright | Playwright と Chromium（OS の依存ライブラリ含む）を導入する。none・latest・バージョン（例: 1.58.0） | string | none |

## Customizations

### VS Code Extensions

- `ms-python.python`
- `charliermarsh.ruff`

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

## Playwright

`playwright` オプションを指定すると、`playwright` パッケージと Chromium（OS の依存ライブラリ含む）をビルド中に入れます。既定は `none`（入れない）です。

```jsonc
"ghcr.io/shira-code-cmd/devcontainer-features/uv-python:1": { "playwright": "latest" }
```

- ブラウザは `/ms-playwright`（`PLAYWRIGHT_BROWSERS_PATH`）に入ります
- Chromium はイメージに含まれるため、`requirements.txt` を変えても再ダウンロードされません
- `requirements.txt` で `playwright` のバージョンを固定する場合は、オプションにも同じバージョンを指定してください。ずれると、対応する Chromium が見つからず起動できません


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/uv-python/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
