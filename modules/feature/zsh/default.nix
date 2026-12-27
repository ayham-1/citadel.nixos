{lib, ...}: {
  flake.nixosModules.citadel-feature-zsh = {
    config,
    pkgs,
    ...
  }: let
    zshUsers = lib.filterAttrs (_: userCfg: userCfg.zsh.enable) config.citadel.users;
  in {
    programs.zsh.enable = lib.mkIf (zshUsers != {}) true;

    users.users =
      lib.mapAttrs (username: _: {
        shell = pkgs.zsh;
      })
      zshUsers;

    home-manager.users =
      lib.mapAttrs (username: _: {
        programs.zsh = {
          enable = true;
          enableCompletion = true;
          autosuggestion = {
            enable = true;
            strategy = ["completion" "history"];
          };
          syntaxHighlighting.enable = true;
          autocd = true;
          oh-my-zsh = {
            enable = true;
            plugins = ["git" "sudo" "gpg-agent" "shrink-path" "vi-mode"];
          };
          shellAliases = {
            myip = "curl ipinfo.io/ip";
            ll = "ls -al";
          };
          history.size = 10000;
        };

        home.packages = with pkgs; [
          fzf
        ];
      })
      zshUsers;
  };
}
