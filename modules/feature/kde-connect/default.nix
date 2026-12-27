{lib, ...}: {
  flake.nixosModules.citadel-feature-kde-connect = {config, ...}: {
    config = lib.mkIf config.citadel.feature.kdeconnect.enable {
      programs.kdeconnect.enable = true;

      networking.firewall = rec {
        allowedTCPPortRanges = [
          {
            from = 1714;
            to = 1764;
          }
        ];
        allowedUDPPortRanges = allowedTCPPortRanges;
      };

      home-manager.users = lib.mkMerge (
        lib.mapAttrsToList (
          username: userCfg:
            lib.mkIf userCfg.kdeconnect.enable {
              ${username} = {
                services.kdeconnect = {
                  enable = true;
                  indicator = true;
                };
              };
            }
        )
        config.citadel.users
      );
    };
  };
}
