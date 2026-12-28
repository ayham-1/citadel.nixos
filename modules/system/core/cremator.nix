{...}: {
  flake.nixosModules.citadel-core-users-cremator = {
    pkgs,
    lib,
    config,
    ...
  }: {
    sops.secrets."users/cremator/password".neededForUsers = true;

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

          hashedPasswordFile = config.sops.secrets."users/cremator/password".path;

          extraGroups = ["networkmanager" "video" "input" "seat" "audio"];

          openssh.authorizedKeys.keys = [
            "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBEuye7nS9bwj75Io0XnlEjyKJvX7g5zmQh2vuI2hVZ2AAAABHNzaDo= yubikey-global-ssh"
          ];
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
