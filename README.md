# Dev Container Features

自分用の [Dev Container Features](https://containers.dev/implementors/features/)。共通の設定をここに寄せて、各プロジェクトの `devcontainer.json` を短くする。

| Feature | 中身 |
| --- | --- |
| [`my-setup`](src/my-setup) | 共通の VS Code 拡張・設定（Prettier、Containers、保存時フォーマット） |
| [`zsh`](src/zsh) | zsh、starship など。履歴を永続化 |
| [`git-config`](src/git-config) | git のユーザー設定、gh、Git 系拡張。gh の認証を永続化 |
| [`node-dev`](src/node-dev) | Node.js、ESLint 拡張・設定 |
| [`uv-python`](src/uv-python) | uv、Python（`/opt/venv`）、Python / Ruff 拡張・設定。Playwright も可 |
| [`claude`](src/claude) | Claude Code。設定・認証を永続化 |
| [`opencode`](src/opencode) | OpenCode。設定・履歴を永続化 |

それぞれ独立。必要なものだけ足す。

## 使い方

```jsonc
{
  "image": "debian:trixie-slim",
  "remoteUser": "vscode",
  "features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/my-setup:9": {},
    "ghcr.io/shira-code-cmd/devcontainer-features/zsh:2": {},
    "ghcr.io/shira-code-cmd/devcontainer-features/git-config:2": {
      "gitUserName": "your-name",
      "gitUserEmail": "you@example.com"
    },
    // 以下は使うものだけ
    "ghcr.io/shira-code-cmd/devcontainer-features/node-dev:1": {},
    "ghcr.io/shira-code-cmd/devcontainer-features/uv-python:1": { "version": "3.14" },
    "ghcr.io/shira-code-cmd/devcontainer-features/claude:3": {},
    "ghcr.io/shira-code-cmd/devcontainer-features/opencode:2": {}
  },
  // requirements.txt がある場合
  "postCreateCommand": "uv pip install -r requirements.txt"
}
```

- `remoteUser` を省略すると root で動く
- `vscode` ユーザーは `common-utils` がビルド中に作る。`uv-python` と `node-dev` だけだと入らないので、`ghcr.io/devcontainers/features/common-utils:2` を足すか、ユーザー入りのイメージを使う
- Dockerfile は ffmpeg などプロジェクト固有のパッケージが要るときだけ
- trixie で docker-in-docker を使うなら `"moby": false`（Moby のパッケージがない）

Feature の版は `devcontainer-lock.json` で固定される。上げるときは次を実行してリビルド。

```bash
devcontainer upgrade --workspace-folder .
```

## データの保存先

ワークスペース内に保存するので、リビルドしても残る。ホスト側の準備は不要。

```
.devcontainer/.persist/
├── .gitignore        # 中身は「*」。丸ごと git の対象外
├── gh/               # ~/.config/gh
├── zsh-history/      # HISTFILE の置き場所
├── claude/           # CLAUDE_CONFIG_DIR（~/.claude）
└── opencode/
    ├── config/       # ~/.config/opencode
    ├── data/         # ~/.local/share/opencode
    └── state/        # ~/.local/state/opencode
```

- プロジェクトごとに独立。最初に一度 `gh auth login` と Claude の `/login` が必要
- **トークンは平文**。git には入らないが、`docker build .` のコンテキストや zip には入る。必要なら `.dockerignore` に `.devcontainer/.persist` を足す
- 仕組み: ビルド時はワークスペースの場所が分からないので、固定パス `/mnt/<feature>/data` を参照させておく。コンテナ作成時に `onCreateCommand`（`/usr/local/share/<feature>/init-data.sh`）がそこから `.persist` へ symlink を張る

## 各 Feature のメモ

オプションの一覧と既定値は `src/<feature>/devcontainer-feature.json` の `options` を見る。

### `my-setup`

- 拡張: `ms-azuretools.vscode-containers`、`esbenp.prettier-vscode`
- 設定: 既定のフォーマッターは Prettier、保存時フォーマット有効

### `zsh`

- Debian / Ubuntu 系のみ
- starship、zsh-autosuggestions、zsh-syntax-highlighting を入れる。`starship` / `autosuggestions` / `syntaxHighlighting` を `false` にすると外せる
- `~/.zshrc` には管理ブロックを追記するだけ。既存の設定は残る
- 履歴の永続化は `persistHistory: false` で切れる
- VS Code の既定ターミナルも zsh になる

### `git-config`

- Debian / Ubuntu 系のみ
- 拡張: `mhutchie.git-graph`、`donjayamanne.githistory`、`eamodio.gitlens`
- `gitUserName` / `gitUserEmail` が空なら何も設定しない
- `github.com` と `gist.github.com` の認証は gh に任せる（`gh auth setup-git` 相当）
- `git push` は VS Code がホストの認証情報を転送するので、gh 未ログインでも通る

### `node-dev`

- 公式の `node` に、保存時の ESLint 自動修正（明示的に保存したときだけ）を足したもの
- Node.js の版は選べない。選びたいなら公式の `node` を直接使う（ESLint 拡張はそちらにも入っている）
- ESLint 本体と設定ファイルはプロジェクト側で用意
- 整形は Prettier 担当。ESLint とぶつかるなら `eslint-config-prettier`

### `uv-python`

- Debian / Ubuntu 系のみ。Python 入りのイメージは不要
- Python は `/opt/python`、仮想環境は `/opt/venv`。`PATH` に入るので `activate` も `sudo` も不要
- `uv sync` / `uv run` も `/opt/venv` を使う（`UV_PROJECT_ENVIRONMENT`）。ワークスペースに `.venv` は作らない
- イメージに uv が既にあれば、それを使う
- `version`: Python の版（既定 `3.14`）
- `playwright`: `latest` か版を指定すると Chromium ごと入る（既定 `none`）。`requirements.txt` で固定しているなら同じ版にする。ずれると Chromium が見つからず起動しない
- Chromium は `/ms-playwright`。イメージに入るので、`requirements.txt` を変えても再ダウンロードされない
- Dockerfile の後に入るので、Dockerfile 内では使えない。パッケージは `postCreateCommand` で入れる
- イメージに `/opt/venv` が既にあるとエラー

### `claude`

- Node.js も自動で入る
- `CLAUDE_CONFIG_DIR=/mnt/claude/data`。`.claude.json` もここに入るので、ホストとは共有されない（初回はオンボーディングが出ることがある）
- 既存の `~/.claude` を引き継ぐなら、Claude を終了してから `cp -a ~/.claude/. <ワークスペース>/.devcontainer/.persist/claude/`

### `opencode`

- ビルド時点の最新版（v2 系）が入る

## 開発

このリポジトリの devcontainer も公開版の Feature を使う。`src/` の変更は、公開してロックファイルを更新するまで反映されない。

公開前に試すには、`src/<name>` を `.devcontainer/features/<name>` にコピーし（gitignore 済み）、`features` に `./features/<name>` を書いてリビルド。Windows では Git Bash で実行する。`initializeCommand` に書くと `cmd.exe` で動くのでダメ。

```bash
rm -rf .devcontainer/features/my-setup && mkdir -p .devcontainer/features && cp -R src/my-setup .devcontainer/features/my-setup
```

### テスト

devcontainer の中で実行する。

```bash
# 個別（-f を変える）
devcontainer features test --skip-scenarios -f zsh -i mcr.microsoft.com/devcontainers/base:debian .

# my-setup・zsh・git-config・node-dev の組み合わせ
devcontainer features test --skip-autogenerated -f my-setup .

# uv-python の playwright オプション
devcontainer features test --skip-autogenerated -f uv-python .
```

- 素の Debian で試すなら `-i debian:trixie-slim -u vscode`（`uv-python` と `node-dev` は不可）
- 一般ユーザーで、1 つずつ実行する。root だと `.persist` を作れずに落ち、並列だと互いのコンテナを消し合う
- PR の CI は、定義ファイルの検証と `version` の上げ忘れチェックだけ。個別テストは手動で `gh workflow run ci.yaml`
- root ユーザーと Ubuntu 系では未確認

### リリース

1. `devcontainer-feature.json` の `version` を上げる
2. main にマージすると、未公開の版だけ自動で公開される
3. 新しい Feature は、GHCR で public になっているか確認する

説明はこの README だけに書く。`src/` には置かない。

## 移行

### `my-setup` 8.x → 9

VS Code の共通設定以外を外した。使うものを足す。

| 8.x で入っていたもの | 9 以降 |
| --- | --- |
| zsh、starship、履歴 | `zsh:2` |
| git、gh、Git 系拡張、`gitUserName` / `gitUserEmail` | `git-config:2` |
| Node.js | `node-dev:1`（`claude` を使うなら不要） |
| Python / Ruff の拡張・設定 | `uv-python:1` |

- オプションは同じ名前のまま新しい Feature へ移す。`my-setup` に残しても効かない
- 保存先は同じなので、履歴と gh のログインは引き継がれる
- `uv-python` なしで Python を書くプロジェクトは、`ms-python.python` と `charliermarsh.ruff` を `devcontainer.json` に直接書く

### それより前

上の 8.x → 9 に加えて、次をやる。

| 移行元 | やること |
| --- | --- |
| `my-setup` 7.x | Claude Code を使うなら `claude:3` を足す。データは引き継がれる |
| `my-setup` 6.x | さらに、OpenCode を使うなら `opencode:2` を足す。データは引き継がれる |
| `my-setup` 5.x | さらに、リビルド後にホストで `cp -a "$MY_DEVCONTAINER_DATA_DIR"/. <ワークスペース>/.devcontainer/.persist/`（しないなら再ログイン） |
| 旧 `python` | 外して `uv-python:1` を足す |
| 旧 `zsh` 1.x、`git-config` 1.x | `zsh:2`、`git-config:2` にする。gh は再ログイン |
| 旧 `claude` 2.x | `claude:3` にする。データを引き継ぐなら、中身を `.devcontainer/.persist/claude/` にコピー |
| 旧 `opencode` 1.x | `opencode:2` にする。データを引き継ぐなら、ホストの `~/.config/opencode`、`~/.local/share/opencode`、`~/.local/state/opencode` の中身を `.devcontainer/.persist/opencode/` の `config`、`data`、`state` にそれぞれコピー |
