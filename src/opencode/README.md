
# OpenCode (opencode)

OpenCode と、設定・履歴のワークスペース内（.devcontainer/.persist/opencode）への永続化

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/opencode:2": {}
}
```



## 含まれるもの

- OpenCode 本体（`ghcr.io/dirien/devcontainer-features/opencode` を `dependsOn` で導入）。コンテナ作成時に `opencode upgrade 2.3.2 --major` を実行します
- 設定・履歴 DB・状態を、ワークスペース内の `.devcontainer/.persist/opencode/` に永続化する仕組み。ホストからの mount は使わず、ホスト側の準備も不要です
  - `~/.config/opencode` → `.devcontainer/.persist/opencode/config`
  - `~/.local/share/opencode` → `.devcontainer/.persist/opencode/data`
  - `~/.local/state/opencode` → `.devcontainer/.persist/opencode/state`
  - `.devcontainer/.persist/` は自身の `.gitignore`（`*`）で git の管理対象から外れます。`my-setup` と併用しても、単独でも同じです

## my-setup 6.x からの移行

OpenCode は `my-setup` 7.0.0 で外れ、この Feature に分離しました。使うプロジェクトでは `opencode:2` を `features` に追加してください。保存先は 6.x と同じなので、データはそのまま引き継がれます。

## 1.x からの移行

1.x はホストの `~/.config/opencode` などを bind mount していました。2.0.0 はワークスペース内に保存します。引き継ぐ場合は、ホストの各ディレクトリの中身を `.devcontainer/.persist/opencode/{config,data,state}` にコピーしてください。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/opencode/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
