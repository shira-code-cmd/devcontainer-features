# uv-python

uv、uv で入れた Python、VS Code の Python / Ruff 拡張・設定。Debian / Ubuntu 系のみ。Python 入りのイメージは不要。

| オプション | 既定 | |
| --- | --- | --- |
| `version` | `3.14` | Python の版。`uv python install` に渡せる形式 |
| `uvVersion` | `latest` | uv の版。イメージに uv があればそちらを使う |
| `playwright` | `none` | `latest` か版を指定すると、Playwright と Chromium を入れる |

- Python は `/opt/python`、仮想環境は `/opt/venv`。`PATH` の先頭に入るので `python` / `pip` / `uv pip` はそのまま使える
- `UV_PROJECT_ENVIRONMENT` も `/opt/venv`。`uv sync` / `uv run` はワークスペースに `.venv` を作らない
- Chromium は `/ms-playwright`。イメージに入るので、`requirements.txt` を変えても再ダウンロードされない
- `requirements.txt` で `playwright` を固定しているなら、オプションも同じ版にする。ずれると Chromium が見つからず起動しない

ほかのメモは[ルートの README](../../README.md#uv-python)。
