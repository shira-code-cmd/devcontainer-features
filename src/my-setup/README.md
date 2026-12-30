
# My Setup (my-setup)

自分の共通 VS Code 拡張・設定（Prettier・Containers・保存時フォーマット）

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/my-setup:9": {}
}
```



## Customizations

### VS Code Extensions

- `ms-azuretools.vscode-containers`
- `esbenp.prettier-vscode`

## 含まれるもの

どのプロジェクトでも使う VS Code の拡張・設定だけを含みます。zsh・git / gh・Node.js・Python は、それぞれ [`zsh`](../zsh)・[`git-config`](../git-config)・[`node-dev`](../node-dev)・[`uv-python`](../uv-python) を追加してください。

## 8.x からの移行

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

## 7.x からの移行

8.0.0 で Claude Code を外し、別の [`claude`](../claude) Feature に分離しました。Claude Code を使うプロジェクトでは `features` に `ghcr.io/shira-code-cmd/devcontainer-features/claude:3` を追加してください。保存先（`.devcontainer/.persist/claude/`）は同じなので、データはそのまま引き継がれます。`CLAUDE_CONFIG_DIR` は `/mnt/claude/data` に変わります。

## 6.x からの移行

7.0.0 で OpenCode を外し、別の [`opencode`](../opencode) Feature に分離しました。OpenCode を使うプロジェクトでは `features` に `ghcr.io/shira-code-cmd/devcontainer-features/opencode:2` を追加してください。保存先（`.devcontainer/.persist/opencode/`）は同じなので、データはそのまま引き継がれます。

## 5.x からの移行

6.0.0 でホストからの bind mount（`MY_DEVCONTAINER_DATA_DIR`）を廃止しました。5.x のデータを引き継ぐ場合は、6.0.0 でコンテナを作り直したあと、ホストで `cp -a "$MY_DEVCONTAINER_DATA_DIR"/. <ワークスペース>/.devcontainer/.persist/` を実行してください。

## 旧 Feature からの移行

旧 `python` は廃止しました。`features` から外し、`uv-python:1` を追加してください。旧 `claude`（2.x）は `claude:3` に、旧 `opencode`（1.x）は `opencode:2` に更新してください。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/my-setup/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
