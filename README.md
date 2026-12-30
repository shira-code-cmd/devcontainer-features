# Dev Container Features

自分の開発環境で共通して使う [Dev Container Features](https://containers.dev/implementors/features/) をまとめたリポジトリです。
共通の VS Code 拡張機能・設定を Feature 側に寄せることで、各プロジェクトの `devcontainer.json` を短く保てます。

## Features

| Feature | 内容 |
| --- | --- |
| [`my-setup`](src/my-setup) | 共通の VS Code 拡張・設定（Prettier・Containers・保存時フォーマット） |
| [`zsh`](src/zsh) | zsh 環境（starship など）と、コマンド履歴のワークスペース内への永続化 |
| [`git-config`](src/git-config) | Git のユーザー設定、GitHub CLI 連携、VS Code の Git 拡張と、gh の認証情報のワークスペース内への永続化 |
| [`node-dev`](src/node-dev) | Node.js と、VS Code の ESLint 拡張・設定。使うプロジェクトだけ追加する |
| [`claude`](src/claude) | Claude Code と、設定・認証情報のワークスペース内への永続化 |
| [`opencode`](src/opencode) | OpenCode と、設定・履歴のワークスペース内への永続化。使うプロジェクトだけ追加する |
| [`uv-python`](src/uv-python) | uv と、uv で導入した Python の仮想環境（`/opt/venv`）、VS Code の Python / Ruff 拡張・設定。オプションで Playwright（Chromium）も入れられる。使うプロジェクトだけ追加する |

各 Feature は独立しているので、必要なものだけを組み合わせて使います。pip や npm のパッケージは `postCreateCommand` などプロジェクト側で入れます。

## 使い方

素の Debian イメージに、必要な Feature を足して使います。Dockerfile は不要です。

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
    // Node.js を使う場合
    "ghcr.io/shira-code-cmd/devcontainer-features/node-dev:1": {},
    // Python を使う場合
    "ghcr.io/shira-code-cmd/devcontainer-features/uv-python:1": { "version": "3.14" },
    // Claude Code を使う場合
    "ghcr.io/shira-code-cmd/devcontainer-features/claude:3": {},
    // OpenCode を使う場合
    "ghcr.io/shira-code-cmd/devcontainer-features/opencode:2": {}
  },
  // requirements.txt がある場合
  "postCreateCommand": "uv pip install -r requirements.txt"
}
```

- `remoteUser` を省略すると root で動きます。`vscode` ユーザーは、`my-setup`・`zsh`・`git-config`・`claude`・`opencode` が依存する `common-utils` がビルド中に作ります（`claude` は 3.0.1、`opencode` は 2.0.1 以降が必要）
- `uv-python` や `node-dev` だけを使う場合は `common-utils` が入らないため、ユーザーがあるイメージ（`mcr.microsoft.com/devcontainers/base:debian` など）を使うか、`ghcr.io/devcontainers/features/common-utils:2` を追加してください
- ffmpeg などプロジェクト固有のパッケージが必要なときだけ、`image` の代わりに Dockerfile を使います
- Debian trixie で docker-in-docker を使う場合は、`"moby": false` を指定してください（Moby のパッケージが trixie にないため）

### Feature の更新

`devcontainer-lock.json` がある場合、Feature のバージョンはそこで固定されます。新しい版を使うには、ロックファイルを更新してからリビルドしてください。

```bash
devcontainer upgrade --workspace-folder .
```

## データの保存先

`zsh`・`git-config`・`claude`・`opencode` は、認証情報・設定・履歴をワークスペース内の `.devcontainer/.persist/` に保存します。ホストからの mount も名前付きボリュームも使わないので、ホスト側での準備は要りません。ワークスペースは devcontainer が元々コンテナに見せているフォルダなので、rebuild してもデータは残ります。

```
<ワークスペース>/.devcontainer/.persist/
├── .gitignore        # 中身は「*」。このディレクトリごと git の管理対象から外れる
├── gh/               # git-config Feature を使う場合のみ。~/.config/gh
├── zsh-history/      # zsh Feature を使う場合のみ。HISTFILE の置き場所
├── claude/           # claude Feature を使う場合のみ。CLAUDE_CONFIG_DIR（~/.claude）
└── opencode/         # opencode Feature を使う場合のみ
    ├── config/       # ~/.config/opencode
    ├── data/         # ~/.local/share/opencode
    └── state/        # ~/.local/state/opencode
```

- ビルド時のコンテナには、ワークスペースの場所がまだ分かりません。そのため、上記の各パスはまず固定のアンカー `/mnt/<feature>/data` を経由させます。コンテナ作成時に各 Feature の `onCreateCommand`（`/usr/local/share/<feature>/init-data.sh`）がディレクトリを作り、アンカーをワークスペースへ向けます
- ディレクトリは自身の `.gitignore` で ignore されるため、各リポジトリの `.gitignore` に追記する必要はありません
- データはプロジェクトごとに独立します。プロジェクトごとに一度 `gh auth login` と Claude の `/login` が必要です
- トークンは平文で保存されます。git には入りませんが、`docker build .` のビルドコンテキストや zip にしたフォルダには含まれます。必要なら `.dockerignore` に `.devcontainer/.persist` を追加してください

## 各 Feature の詳細

### `my-setup`

どのプロジェクトでも使う VS Code の拡張・設定をまとめた Feature です。

- VS Code 拡張
  - `ms-azuretools.vscode-containers`
  - `esbenp.prettier-vscode`
- VS Code 設定
  - デフォルトフォーマッター: Prettier
  - 保存時フォーマット: 有効

### `zsh`

- zsh がなければ apt でインストールします（Debian / Ubuntu 系イメージが対象）
- 有効なオプションに応じて以下を導入します
  - `starship`（公式インストーラで `/usr/local/bin` にインストール）
  - `zsh-autosuggestions`
  - `zsh-syntax-highlighting`
- リモートユーザーの `~/.zshrc` に管理ブロックを追記します（既存の設定は保持し、再実行時はブロックだけ置き換えます）
- オプション `starship` / `autosuggestions` / `syntaxHighlighting`（既定 `true`）で個別に無効化できます
- コマンド履歴は `.devcontainer/.persist/zsh-history` に保存します。オプション `persistHistory`（既定 `true`）で無効化できます
- VS Code の Linux のデフォルトターミナルを zsh にします

### `git-config`

- VS Code 拡張 `mhutchie.git-graph`・`donjayamanne.githistory`・`eamodio.gitlens` を含みます
- `gitUserName` / `gitUserEmail` を指定すると、`git config --global` に名前とメールを設定します（空の場合は設定しません）
- `~/.config/gh` は `.devcontainer/.persist/gh` を指します（[データの保存先](#データの保存先)）
- `gh` は `ghcr.io/devcontainers/features/github-cli` を依存としてインストールします
- `github.com` / `gist.github.com` の credential helper に `!gh auth git-credential` を設定します（`gh auth setup-git` 相当）
- ホストの `~/.config/gh` とは共有されないため、プロジェクトごとにコンテナ内で一度 `gh auth login` を実行してください。コンテナにはキーチェーンがないため、トークンは `hosts.yml` に平文で保存され、rebuild 後も残ります
- `git push` だけは、VS Code がホストの認証情報を転送するため `gh` の状態に関係なく動きます

### `node-dev`

Node.js を使うプロジェクトだけに追加する Feature です。

- Node.js は `dependsOn` で導入されます（`devcontainers/features/node`）。バージョンは選べません。指定したい場合は、この Feature の代わりに公式の `node` を直接使ってください
- VS Code の ESLint 拡張を入れ、明示的に保存したときに ESLint の自動修正を実行します
- ESLint 本体と設定ファイルは含みません。プロジェクト側で用意してください
- 整形は `my-setup` の Prettier に任せる想定です。ESLint の整形ルールとぶつかる場合は `eslint-config-prettier` で無効にしてください

### `uv-python`

Python を使うプロジェクトだけに追加する Feature です。Python 入りのイメージは不要です。

- uv と、uv で導入した Python の仮想環境 `/opt/venv` を用意します。`PATH` に入るため、`activate` も `sudo` も不要です
- オプション `version`（既定 `3.14`）で Python のバージョンを指定できます
- オプション `playwright`（既定 `none`）に `latest` かバージョンを指定すると、Playwright と Chromium もビルド中に入れます。`requirements.txt` で `playwright` のバージョンを固定する場合は、同じバージョンを指定してください
- VS Code の Python / Ruff 拡張・設定も含みます
- Feature は Dockerfile の後に実行されるため、Dockerfile の中ではこの Python を使えません。パッケージは `postCreateCommand` で入れてください
- イメージに `/opt/venv` が既にある場合は、エラーで止まります
- `my-setup` なしでも動きます

### `claude`

Claude Code を使うプロジェクトに追加する Feature です。

- 本体は `dependsOn` で導入されます（`anthropics/devcontainer-features/claude-code`）。Node.js も自動で入ります
- `CLAUDE_CONFIG_DIR=/mnt/claude/data`（実体は `.devcontainer/.persist/claude`）を設定します（コンテナ内の `~/.claude` は symlink）
  - 状態ファイル `.claude.json` もこのディレクトリに保存されるため、ホストの `~/.claude.json` とは共有されません。初回起動時にオンボーディングが表示されることがあります
  - ホストのログイン情報は引き継がれません。プロジェクトごとにコンテナ内で一度 `/login` してください（`.credentials.json` に保存され、rebuild 後も維持されます）
- 既存の `~/.claude` を引き継ぐ場合は、Claude を終了してから `cp -a ~/.claude/. <ワークスペース>/.devcontainer/.persist/claude/` でコピーしてください
- `my-setup` なしでも動きます

### `opencode`

OpenCode を使うプロジェクトだけに追加する Feature です。

- 本体は `dependsOn` で導入されます（`dirien/devcontainer-features/opencode`）。ビルド時点の最新版（v2 系）が入ります
- 設定・履歴 DB・状態は `.devcontainer/.persist/opencode/{config,data,state}` に保存されます（`~/.config/opencode`、`~/.local/share/opencode`、`~/.local/state/opencode` は symlink）
- `my-setup` なしでも動きます

## 開発

### このリポジトリの devcontainer

このリポジトリの [`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json) も、公開済みの Feature を `ghcr.io` から参照して使っています。`src/` を変更しても、公開（リリース）してロックファイルを更新するまで、この開発環境には反映されません。

開発中の Feature を手元で試したいときは、`features` に `./features/<name>` を指定し、リビルドの前に `src/<name>` を `.devcontainer/features/<name>` へコピーしてください（ローカル Feature は `.devcontainer/` 配下にしか置けないため。コピー先は `.gitignore` 済み）。

```bash
rm -rf .devcontainer/features/my-setup && mkdir -p .devcontainer/features && cp -R src/my-setup .devcontainer/features/my-setup
```

Windows では、このコマンドを Git Bash で実行してください。`initializeCommand` に書くと `cmd.exe` で実行されるため、動きません。

### テスト

Feature の追加・変更後は、リポジトリの devcontainer 内でテストできます。

```bash
devcontainer features test --skip-scenarios -f my-setup -i mcr.microsoft.com/devcontainers/base:debian .
devcontainer features test --skip-scenarios -f zsh -i mcr.microsoft.com/devcontainers/base:debian .
devcontainer features test --skip-scenarios -f git-config -i mcr.microsoft.com/devcontainers/base:debian .
devcontainer features test --skip-scenarios -f node-dev -i mcr.microsoft.com/devcontainers/base:debian .
devcontainer features test --skip-scenarios -f claude -i mcr.microsoft.com/devcontainers/base:debian .
devcontainer features test --skip-scenarios -f opencode -i mcr.microsoft.com/devcontainers/base:debian .
devcontainer features test --skip-scenarios -f uv-python -i mcr.microsoft.com/devcontainers/base:debian .

# my-setup・zsh・git-config・node-dev の組み合わせ（debian:trixie-slim + vscode ユーザー）
devcontainer features test --skip-autogenerated -f my-setup .

# uv-python の playwright オプション（debian:trixie-slim + vscode ユーザー）
devcontainer features test --skip-autogenerated -f uv-python .
```

素の Debian で試すときは、`-i debian:trixie-slim -u vscode` を指定します（`common-utils` に依存する `my-setup`・`zsh`・`git-config`・`claude`・`opencode` のみ）。

PR では以下が自動で実行されます。

- `devcontainer-feature.json` の検証
- 変更した Feature の `version` が上がっているかの確認

各 Feature の自動テスト（`mcr.microsoft.com/devcontainers/base:debian`、デフォルトオプションのみ）は時間がかかるため、手動実行のときだけ走ります。大きく変えたときは Actions 画面の「Run workflow」か `gh workflow run ci.yaml` で実行してください。テストは Debian 系イメージの一般ユーザーでのみ行っており、root ユーザーや Ubuntu 系イメージでの動作は確認していません。

## リリース

1. `src/<feature>/devcontainer-feature.json` の `version` を更新する
2. main ブランチにマージする
3. src/ を変えた main への push で `Release dev container features & Generate Documentation` が自動実行され、未公開の version だけが公開される
4. 初回公開した Feature は GHCR のパッケージ設定で public にする

Feature は `ghcr.io/shira-code-cmd/devcontainer-features/<feature>:<major>` で参照できます。

## 旧バージョンからの移行

### `my-setup` 8.x から

9.0.0 で `my-setup` を用途ごとに分け、共通の VS Code 設定だけを残しました。使うものを `features` に追加してください。

| 8.x で入っていたもの | 9.0.0 以降 |
| --- | --- |
| zsh・starship・コマンド履歴 | `ghcr.io/shira-code-cmd/devcontainer-features/zsh:2` |
| git・gh・Git 拡張、`gitUserName` / `gitUserEmail` | `ghcr.io/shira-code-cmd/devcontainer-features/git-config:2` |
| Node.js | `ghcr.io/shira-code-cmd/devcontainer-features/node-dev:1`（`claude` を使う場合は `claude` が自動で入れます） |
| Python / Ruff の拡張・設定 | `ghcr.io/shira-code-cmd/devcontainer-features/uv-python:1` |

- `gitUserName` / `gitUserEmail` と zsh のオプションは、名前を変えずに新しい Feature へ移してください。`my-setup` に残しても効きません
- 保存先（`.devcontainer/.persist/gh/`・`zsh-history/`）は同じなので、gh のログインとコマンド履歴はそのまま引き継がれます
- `uv-python` を使わずに Python を書いているプロジェクトでは、拡張（`ms-python.python`・`charliermarsh.ruff`）と設定を `devcontainer.json` に直接書いてください
- 8.x の `python-envs.defaultEnvManager`（`ms-python.python:system`）は廃止しました

### `my-setup` 7.x から

8.0.0 で Claude Code を外し、[`claude`](src/claude) Feature に分離しました。Claude Code を使うプロジェクトでは `features` に `ghcr.io/shira-code-cmd/devcontainer-features/claude:3` を追加してください。保存先は同じなので、ログイン情報・設定・memory はそのまま引き継がれます。

### `my-setup` 6.x から

7.0.0 で OpenCode を外し、[`opencode`](src/opencode) Feature に分離しました。OpenCode を使うプロジェクトでは `features` に `ghcr.io/shira-code-cmd/devcontainer-features/opencode:2` を追加してください。保存先は同じなので、データはそのまま引き継がれます。

### `my-setup` 5.x から

6.0.0 でホストからの bind mount を廃止しました。ホスト側の環境変数 `MY_DEVCONTAINER_DATA_DIR` は不要です。データは各ワークスペースの `.devcontainer/.persist/` に保存されます（[データの保存先](#データの保存先)を参照）。

5.x のデータを引き継ぐ場合は、6.0.0 でコンテナを作り直したあと、ホストで次のようにコピーしてください。引き継がない場合は、プロジェクトごとに `gh auth login` と Claude の `/login` をやり直してください。

```bash
cp -a "$MY_DEVCONTAINER_DATA_DIR"/. <ワークスペース>/.devcontainer/.persist/
```

### `my-setup` 3.x 以前と、旧 `python` / `claude` / `opencode` から

- `python` Feature は廃止しました。`features` から外し、[`uv-python`](src/uv-python) を追加してください（VS Code の拡張・設定も入っています）
- 旧 `claude`（2.x）は `claude:3` に、旧 `opencode`（1.x）は `opencode:2` に更新してください

### `my-setup` 2.x + `zsh` 1.x + `git-config` 1.x から

`zsh` と `git-config` は `my-setup` 3.0.0 に統合されたあと、2.0.0 として再び独立しました。`my-setup:9`・`zsh:2`・`git-config:2` に更新してください。オプションはそのまま使えます。`git-config` 1.x はホストの `~/.config/gh` を mount していましたが、2.0.0 はワークスペース内に保存するため、プロジェクトごとに一度 `gh auth login` が必要です。Claude Code や OpenCode を使う場合は、それぞれの Feature も追加してください。

廃止した Feature の公開済みの旧バージョンは ghcr に残っています。
