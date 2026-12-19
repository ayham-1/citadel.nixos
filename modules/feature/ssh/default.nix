{lib, ...}: {
  flake.nixosModules.citadel-features-ssh = {
    config,
    pkgs,
    ...
  }: {
    home-manager.users = lib.mkMerge (
      lib.mapAttrsToList (
        username: userCfg:
          lib.mkIf userCfg.ssh.enable {
            ${username} = {
              programs.ssh = {
                enable = true;
                enableDefaultConfig = false;

                matchBlocks =
                  {
                    "*" = {
                      forwardAgent = false;
                      addKeysToAgent = "yes";
                      compression = false;
                      serverAliveInterval = 0;
                      serverAliveCountMax = 3;
                      hashKnownHosts = true;
                      userKnownHostsFile = "~/.ssh/known_hosts";
                      controlMaster = "no";
                      controlPath = "~/.ssh/master-%r@%n:%p";
                      controlPersist = "no";
                      identityFile = "~/.ssh/id_ed25519_sk";
                    };
                  }
                  // lib.mapAttrs (_: hostCfg: {
                    inherit (hostCfg) hostname user identityFile identitiesOnly extraOptions;
                  })
                  userCfg.ssh.hosts;
              };
            };
          }
      )
      config.citadel.users
    );
  };
}
