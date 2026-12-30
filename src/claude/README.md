
# Claude Code (claude)

Claude Code と、設定・認証情報のワークスペース内（.devcontainer/.persist/claude）への永続化

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/claude:3": {}
}
```



## 含まれるもの

- Claude Code 本体（`ghcr.io/anthropics/devcontainer-features/claude-code` を `dependsOn` で導入）。Node.js も自動で入ります
- 設定・認証情報を、ワークスペース内の `.devcontainer/.persist/claude/` に永続化する仕組み。ホストからの mount は使わず、ホスト側の準備も不要です
  - `CLAUDE_CONFIG_DIR=/mnt/claude/data`（実体は `.devcontainer/.persist/claude`）を設定します。コンテナ内の `~/.claude` も同じ場所への symlink です
  - 状態ファイル `.claude.json` もこのディレクトリに保存されるため、ホストの `~/.claude.json` とは共有されません。初回起動時にオンボーディングが表示されることがあります
  - データはプロジェクトごとに独立します。プロジェクトごとにコンテナ内で一度 `/login` してください（`.credentials.json` に保存され、rebuild 後も維持されます）
  - `.devcontainer/.persist/` は自身の `.gitignore`（`*`）で git の管理対象から外れます。`zsh` や `git-config` と併用しても、単独でも同じです
- 既存の `~/.claude` を引き継ぐ場合は、Claude を終了してから `cp -a ~/.claude/. <ワークスペース>/.devcontainer/.persist/claude/` でコピーしてください

## my-setup 7.x からの移行

Claude Code は `my-setup` 8.0.0 で外れ、この Feature に分離しました。使うプロジェクトでは `claude:3` を `features` に追加してください。保存先は 7.x と同じなので、ログイン情報・設定・memory はそのまま引き継がれます。`CLAUDE_CONFIG_DIR` は `/mnt/my-setup/data/claude` から `/mnt/claude/data` に変わります。

## 2.x からの移行

旧 `claude` Feature（2.x）は `my-setup` 4.0.0 に統合されたあと、3.0.0 として再び独立しました。2.x のデータを引き継ぐ場合は、その中身を `.devcontainer/.persist/claude/` にコピーしてください。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/claude/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
