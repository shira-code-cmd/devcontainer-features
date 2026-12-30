
# Node.js Dev (node-dev)

Node.js と、VS Code の ESLint 拡張・設定

## Example Usage

```json
"features": {
    "ghcr.io/shira-code-cmd/devcontainer-features/node-dev:1": {}
}
```



## Customizations

### VS Code Extensions

- `dbaeumer.vscode-eslint`

## 含まれるもの

- Node.js（`ghcr.io/devcontainers/features/node` を `dependsOn` で導入）。バージョンは選べません。指定したい場合は、この Feature の代わりに公式の `node` を直接使ってください
- VS Code の ESLint 拡張と、明示的に保存したときに ESLint の自動修正を実行する設定

ESLint 本体と設定ファイルは含みません。プロジェクト側で用意してください。

## my-setup 8.x からの移行

Node.js は `my-setup` 9.0.0 で外れました。`npm` などを使うプロジェクトでは `node-dev:1` を `features` に追加してください。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/shira-code-cmd/devcontainer-features/blob/main/src/node-dev/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
