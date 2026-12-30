
# Zsh (zsh)

starship・自動提案・シンタックスハイライト付きの zsh 環境と、コマンド履歴のワークスペース内（.devcontainer/.persist/zsh-history）への永続化

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/zsh:2": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| starship | starship プロンプトをインストールして ~/.zshrc で初期化する | boolean | true |
| autosuggestions | zsh-autosuggestions をインストールして ~/.zshrc で読み込む | boolean | true |
| persistHistory | zsh のコマンド履歴をワークスペース内（.devcontainer/.persist）に保存し、コンテナを作り直しても引き継ぐ | boolean | true |
| syntaxHighlighting | zsh-syntax-highlighting をインストールして ~/.zshrc で読み込む | boolean | true |

## 含まれるもの

- zsh 本体と、オプションで選んだ starship・zsh-autosuggestions・zsh-syntax-highlighting（Debian / Ubuntu 系イメージが対象）
- リモートユーザーの `~/.zshrc` への管理ブロックの追記。既存の設定は保持します
- コマンド履歴を、ワークスペース内の `.devcontainer/.persist/zsh-history/` に永続化する仕組み。ホスト側の準備は不要です
  - ディレクトリは自身の `.gitignore`（`*`）で git の管理対象から外れます
  - データはプロジェクトごとに独立します

## my-setup 8.x からの移行

zsh 環境は `my-setup` 9.0.0 で外れ、この Feature に分離しました。`zsh:2` を `features` に追加し、`my-setup` に指定していた zsh のオプションはこちらへ移してください。保存先は 8.x と同じなので、履歴はそのまま引き継がれます。

## 1.x からの移行

旧 `zsh` Feature（1.x）は `my-setup` 3.0.0 に統合されたあと、2.0.0 として再び独立しました。オプションはそのまま使えます。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/zsh/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
