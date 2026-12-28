{lib, ...}: {
  flake.nixosModules.citadel-feature-fish = {
    config,
    pkgs,
    ...
  }: let
    fishUsers = lib.filterAttrs (_: userCfg: userCfg.fish.enable) config.citadel.users;
  in {
    programs.fish.enable = lib.mkIf (fishUsers != {}) true;

    environment.systemPackages = with pkgs; [
      grc
    ];

    users.users =
      lib.mapAttrs (username: _: {
        shell = pkgs.fish;
      })
      fishUsers;

    home-manager.users =
      lib.mapAttrs (username: _: {
        programs.fish = {
          enable = true;

          interactiveShellInit = ''
            #set fish_greeting # Disable greeting
            fish_vi_key_bindings
          '';

          shellAliases = {
            ll = "ls -la";
            gs = "git status";
          };

          plugins = [
            {
              name = "z";
              src = pkgs.fishPlugins.z.src;
            }
            {
              name = "grc";
              src = pkgs.fishPlugins.grc.src;
            }
            {
              name = "fzf-fish";
              src = pkgs.fishPlugins.fzf-fish.src;
            }
          ];
        };
      })
      fishUsers;
  };
}
