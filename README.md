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

## コーディングエージェント（Claude Code と Codex）

`config/skills` の dev- スキルでは、全体を見る作業（統括・要件・構成・結合テストと、それらの検証）を Claude Code が受け持つ。単位の中で閉じる作業（実装・修正・単体テスト・簡潔化・文書と、それらの検証）は、Claude Code が `codex exec` で起動した Codex に任せる。担当は各スキルが指定し、任せ方は `config/skills/dev-core-delegate/SKILL.md` にある。

`claude` と `codex` は `home.nix` で導入される。導入後に、それぞれ一度だけログインする。

```sh
claude                 # 初回起動時にログインする
codex login            # ChatGPT のアカウントでログインする（ブラウザが無い環境では codex login --device-auth）
codex login status     # ログインできたか確かめる
```

API キーで使う場合は、`codex login` の代わりに `printenv OPENAI_API_KEY | codex login --with-api-key` を実行する。

Claude Code のサンドボックスを有効にしている場合、その中では `codex` が OpenAI に接続できず、Codex 自身のサンドボックスも起動できない。`~/.claude/settings.json` で `codex exec` をサンドボックスの対象から外す。Codex は自分のサンドボックス（`--sandbox workspace-write`）の中で動く。

```json
{
  "sandbox": {
    "excludedCommands": ["codex exec *"]
  }
}
```

除外しても、実行前の許可の確認は通常どおり行われる。毎回の確認を省くには、同じファイルの `permissions.allow` に `"Bash(codex exec *)"` を加える。

Codex が使えないとき（未導入・未ログイン・利用上限など）は、Claude のサブエージェントが代わりに作業し、そのことを報告する。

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

