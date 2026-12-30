
# Git Config (git-config)

Git のユーザー設定と GitHub CLI 連携、VS Code の Git 拡張、gh の認証情報のワークスペース内（.devcontainer/.persist/gh）への永続化

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/git-config:2": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| gitUserName | git config --global user.name に設定する値（空の場合は設定しない） | string | - |
| gitUserEmail | git config --global user.email に設定する値（空の場合は設定しない） | string | - |

## Customizations

### VS Code Extensions

- `mhutchie.git-graph`
- `donjayamanne.githistory`
- `eamodio.gitlens`

## 含まれるもの

- git と GitHub CLI（`gh` は `dependsOn` で導入）
- `git config --global` の名前・メールと、`github.com` / `gist.github.com` の credential helper（`gh auth setup-git` 相当）
- gh の認証情報を、ワークスペース内の `.devcontainer/.persist/gh/` に永続化する仕組み。ホストからの mount は使わず、ホスト側の準備も不要です
  - ディレクトリは自身の `.gitignore`（`*`）で git の管理対象から外れます
  - データはプロジェクトごとに独立します。プロジェクトごとに一度 `gh auth login` が必要です
  - トークンは平文で保存されます

## my-setup 8.x からの移行

git / gh 連携は `my-setup` 9.0.0 で外れ、この Feature に分離しました。`git-config:2` を `features` に追加し、`gitUserName` / `gitUserEmail` はこちらへ移してください。保存先は 8.x と同じなので、gh のログインはそのまま引き継がれます。

## 1.x からの移行

旧 `git-config` Feature（1.x）は `my-setup` 3.0.0 に統合されたあと、2.0.0 として再び独立しました。1.x はホストの `~/.config/gh` を mount していましたが、2.0.0 はワークスペース内に保存するため、プロジェクトごとに一度 `gh auth login` が必要です。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/git-config/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
