{ config, pkgs, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  # 初回導入時のリリース。以後の通常更新では変更しない。
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;
  xdg.enable = true;

  # パッケージは一つずつ追加する。
  home.packages = with pkgs; [
  ];

  # ~/.config 配下へのライブリンク（設定を追加するたびに記述）
  xdg.configFile = {
  };

  # $HOME 直下・~/.local/bin へのライブリンク
  home.file = {
  };

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
}
