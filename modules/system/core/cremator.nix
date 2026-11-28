{...}: {
  flake.nixosModules.citadel-core-users-cremator = {
    pkgs,
    lib,
    config,
    ...
  }: {
    sops.secrets."users/ayham/password".neededForUsers = true;

    users = {
      # the 'cremator' is responsible for nix store management,
      # and possibly also for other maintenance-related jobs
      # i.e. the administrator
      users = {
        "cremator" = {
          description = "Maintains the Citadel Realm.";
          group = "cremator";

          shell = pkgs.bash;
          isNormalUser = true;

          hashedPasswordFile = config.sops.secrets."users/ayham/password".path;

          extraGroups = ["networkmanager"];
        };
      };
      groups.cremator = {};
    };

    security.sudo.enable = false;
    security.doas = {
      enable = true;
      extraRules = [
        {
          groups = ["cremator" "testuser"];
          noPass = false;
        }
      ];
    };
  };
}
