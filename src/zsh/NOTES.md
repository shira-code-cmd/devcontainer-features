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
