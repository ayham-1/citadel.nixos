{lib, ...}: {
  flake.nixosModules.citadel-features-git = {config, ...}: {
    home-manager.users = lib.mkMerge (
      lib.mapAttrsToList (
        username: userCfg:
          lib.mkIf userCfg.git.enable {
            ${username} = {
              programs.git = {
                enable = true;
                lfs.enable = true;

                signing = {
                  signByDefault = true;
                  key = userCfg.git.key;
                };

                settings = {
                  user = {
                    name = userCfg.git.name;
                    email = userCfg.git.email;
                  };

                  # very questionable, but needed for sshfs
                  safe = {
                    directory = "*";
                  };
                };
              };

              programs.diff-so-fancy = {
                enable = true;
                enableGitIntegration = true;
              };
            };
          }
      )
      config.citadel.users
    );
  };
}
