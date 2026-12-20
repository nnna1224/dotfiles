# dotfiles

Standalone Home Manager（Nix Flakes）でユーザー環境を管理する dotfiles。
設定の中身は `config/` 配下の通常ファイルとし、`mkOutOfStoreSymlink` で書き込み可能なリンクとして配置する。

## 構成

```text
dotfiles/
├── flake.nix      # homeConfigurations.default（USER / HOME を --impure で取得）
├── home.nix       # パッケージとリンク定義
├── bin/           # bootstrap / update-dotfiles / uninstall-dotfiles
└── config/        # 各アプリのネイティブ設定（nvim, skills は Submodule）
```

## 適用

```sh
home-manager switch --impure --flake "$HOME/dotfiles#default"
```

新規ファイルは `git add` してから Flake に含まれる。
