## 含まれるもの

- Node.js（`dependsOn` で導入。オプションでは無効化できません）
- gh・zsh 履歴を、ワークスペース内の `.devcontainer/.persist/` に永続化する仕組み。ホストからの mount は使わず、ホスト側の準備も不要です
  - ディレクトリは自身の `.gitignore`（`*`）で git の管理対象から外れます
  - データはプロジェクトごとに独立します。プロジェクトごとに一度 `gh auth login` が必要です

## 7.x からの移行

8.0.0 で Claude Code を外し、別の [`claude`](../claude) Feature に分離しました。Claude Code を使うプロジェクトでは `features` に `ghcr.io/shira-code-cmd/devcontainer-features/claude:3` を追加してください。保存先（`.devcontainer/.persist/claude/`）は同じなので、データはそのまま引き継がれます。`CLAUDE_CONFIG_DIR` は `/mnt/claude/data` に変わります。

## 6.x からの移行

7.0.0 で OpenCode を外し、別の [`opencode`](../opencode) Feature に分離しました。OpenCode を使うプロジェクトでは `features` に `ghcr.io/shira-code-cmd/devcontainer-features/opencode:2` を追加してください。保存先（`.devcontainer/.persist/opencode/`）は同じなので、データはそのまま引き継がれます。

## 5.x からの移行

6.0.0 でホストからの bind mount（`MY_DEVCONTAINER_DATA_DIR`）を廃止しました。5.x のデータを引き継ぐ場合は、6.0.0 でコンテナを作り直したあと、ホストで `cp -a "$MY_DEVCONTAINER_DATA_DIR"/. <ワークスペース>/.devcontainer/.persist/` を実行してください。

## 旧 Feature からの移行

`python` は `my-setup` に統合され、非推奨になりました。`features` から外し、`my-setup` を `:8` にしてください。旧 `claude`（2.x）は `claude:3` に、旧 `opencode`（1.x）は `opencode:2` に更新してください。
