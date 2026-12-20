{
  description = "Portable cross-platform dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";
      system = builtins.currentSystem;

      # dotfiles の実体の場所。bin/ のコマンドが自身の位置から設定する。
      # 直接 home-manager を実行して未指定の場合は ~/dotfiles
      dotfilesEnv = builtins.getEnv "DOTFILES";
      dotfilesDir =
        if dotfilesEnv != "" then dotfilesEnv else "${homeDirectory}/dotfiles";
    in {
      homeConfigurations.default =
        assert username != "" && username != "root";
        assert homeDirectory != "";
        assert nixpkgs.lib.hasPrefix "/" dotfilesDir;
        assert builtins.pathExists "${dotfilesDir}/flake.nix";
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            # unfree は明示したものだけ許可する
            config.allowUnfreePredicate = pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "claude-code"
              ];
          };
          extraSpecialArgs = { inherit dotfilesDir; };
          modules = [
            ./home.nix
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
            }
          ];
        };
    };
}
