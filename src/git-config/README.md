# git-config

git のユーザー設定、gh、VS Code の Git 系拡張。Debian / Ubuntu 系のみ。

| オプション | 既定 | |
| --- | --- | --- |
| `gitUserName` | 空 | `user.name`。空なら設定しない |
| `gitUserEmail` | 空 | `user.email`。空なら設定しない |

- gh の認証は `.devcontainer/.persist/gh/` に残る。トークンは平文
- プロジェクトごとに一度 `gh auth login`

挙動のメモは[ルートの README](../../README.md#git-config)。
