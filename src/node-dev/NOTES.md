## 含まれるもの

- Node.js（`ghcr.io/devcontainers/features/node` を `dependsOn` で導入）。バージョンは選べません。指定したい場合は、この Feature の代わりに公式の `node` を直接使ってください
- VS Code の ESLint 拡張と、明示的に保存したときに ESLint の自動修正を実行する設定

ESLint 本体と設定ファイルは含みません。プロジェクト側で用意してください。

## my-setup 8.x からの移行

Node.js は `my-setup` 9.0.0 で外れました。`npm` などを使うプロジェクトでは `node-dev:1` を `features` に追加してください。
