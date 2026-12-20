# dotfiles

Standalone Home Manager（Nix Flakes）でユーザー環境を管理する dotfiles。
設定の中身は `config/` 配下の通常ファイルとし、`mkOutOfStoreSymlink` で書き込み可能なリンクとして配置する。

## 構成

```text
dotfiles/
├── flake.nix      # homeConfigurations.default（USER / HOME を --impure で取得）
├── home.nix       # パッケージとリンク定義
├── bin/           # bootstrap / update-dotfiles / uninstall-dotfiles
└── config/        # 各アプリのネイティブ設定
```

## 新しい環境への導入

Nix が使える環境で実行する。git は一時的に用意されるので、事前の導入は不要。

```sh
nix --extra-experimental-features "nix-command flakes" shell nixpkgs#git -c sh -c 'git clone https://github.com/nnna1224/dotfiles.git "$HOME/dotfiles" && sh "$HOME/dotfiles/bin/bootstrap"'
```

push する場合は、導入後に `gh auth login` と `gh auth setup-git` を実行する。

## 適用

```sh
sh bin/bootstrap      # 初回
update-dotfiles       # 更新
```

## デフォルトシェルを zsh にする

ログインシェルの変更は OS 側の作業で、dotfiles のコマンドでは行わない。

NixOS / NixOS-WSL では、システムの構成ファイル（既定は `/etc/nixos/configuration.nix`。flake で管理している場合はその `nixosConfigurations`）の `{ ... }` の中に書き、`sudo nixos-rebuild switch` する。

```nix
programs.zsh.enable = true;
users.users.<ユーザー名>.shell = pkgs.zsh;
```

どのファイルが使われているかは `echo $NIX_PATH` の `nixos-config=` で確かめられる。

その他の Linux / macOS では、zsh のパスを `/etc/shells` に追加してから `chsh` する。

```sh
command -v zsh | sudo tee -a /etc/shells
chsh -s "$(command -v zsh)"
```

プロンプトのアイコン表示には、端末側で Nerd Font を設定する。

