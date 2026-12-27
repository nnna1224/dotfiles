{ config, lib, pkgs, dotfilesDir, ... }:

let
  link = config.lib.file.mkOutOfStoreSymlink;

  # Skills を読み込むエージェントの探索先
  skillDirs = [
    ".agents/skills" # 汎用（Codex など）
    ".claude/skills" # Claude Code
  ];
  skillNames = builtins.attrNames
    (lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./config/skills));

  # config/skills 直下の各スキルを、すべての探索先に配置する
  skillLinks = lib.listToAttrs (lib.concatMap
    (dir: map
      (name: lib.nameValuePair "${dir}/${name}" {
        source = link "${dotfilesDir}/config/skills/${name}";
      })
      skillNames)
    skillDirs);
in
{
  # 初回導入時のリリース。以後の通常更新では変更しない。
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;
  xdg.enable = true;

  home.packages = with pkgs; [
    git
    gh
    openssh
    neovim
    claude-code
    codex

    # config/nvim が呼ぶ外部コマンド
    gcc # nvim-treesitter のパーサーのコンパイル
    tree-sitter # nvim-treesitter（main ブランチ）のパーサーの生成
    ripgrep # Telescope live_grep
    fd # Telescope find_files
    lazygit # <leader>gg
    yazi # yazi.nvim

    # シェル（config/zsh が読み込むもの）
    zsh
    sheldon
    fzf # fzf-tab
    starship
    direnv
    nix-direnv
    eza
    bat

    # 単体で使うコマンド
    ouch
  ];

  # ~/.config 配下へのライブリンク
  xdg.configFile = {
    "git".source = link "${dotfilesDir}/config/git";
    "nvim".source = link "${dotfilesDir}/config/nvim";
    "sheldon".source = link "${dotfilesDir}/config/sheldon";
    "starship.toml".source = link "${dotfilesDir}/config/starship.toml";
    "direnv".source = link "${dotfilesDir}/config/direnv";
    "nix".source = link "${dotfilesDir}/config/nix";
  };

  # $HOME 直下・~/.local/bin へのライブリンク
  home.file = {
    ".zshrc".source = link "${dotfilesDir}/config/zsh/.zshrc";
    ".zsh_aliases".source = link "${dotfilesDir}/config/zsh/.zsh_aliases";
    ".local/bin/update-dotfiles".source = link "${dotfilesDir}/bin/update-dotfiles";
    ".local/bin/uninstall-dotfiles".source = link "${dotfilesDir}/bin/uninstall-dotfiles";
  } // skillLinks;

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
}
