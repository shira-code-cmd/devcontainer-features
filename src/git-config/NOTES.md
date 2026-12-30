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
