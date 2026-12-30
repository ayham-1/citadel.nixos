{lib, ...}: {
  flake.nixosModules.citadel-core-users-cremator = {
    pkgs,
    config,
    ...
  }: {
    sops.secrets."users/cremator/password".neededForUsers = true;

    users = {
      mutableUsers = false;

      # the 'cremator' is responsible for nix store management,
      # and possibly also for other maintenance-related jobs
      # i.e. the administrator
      users = {
        root.hashedPassword = "!"; # no root password login

        "cremator" = {
          description = "Maintainer of the Citadel Realm.";
          group = "cremator";

          shell = pkgs.bash;
          isNormalUser = true;

          hashedPasswordFile = config.sops.secrets."users/cremator/password".path;

          extraGroups = ["networkmanager" "wheels"];

          openssh.authorizedKeys.keys = [
            "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBEuye7nS9bwj75Io0XnlEjyKJvX7g5zmQh2vuI2hVZ2AAAABHNzaDo= yubikey-global-ssh"
          ];
        };
      };
      groups.cremator = {};
    };

    security.pam.services = lib.genAttrs ["polkit-1" "login" "su"] (name: {
      rules.auth.cremator-skip-u2f = {
        order = config.security.pam.services.${name}.rules.auth.u2f.order - 5;
        control = "[success=1 default=ignore]";
        modulePath = "${config.security.pam.package}/lib/security/pam_succeed_if.so";
        args = ["quiet" "user" "in" "cremator:kiosk"];
      };
    });

    security = {
      sudo.enable = false;
      doas.enable = false;

      # run0 authenticates through polkit
      polkit = {
        enable = true;
        adminIdentities = ["unix-user:cremator"];
      };
    };
    system.tools.nixos-rebuild.enableRun0Elevation = true;

    # lets cremator copy locally built systems to this machine
    nix.settings.trusted-users = ["cremator"];

    services.openssh.settings.PermitRootLogin = "no";

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.systemd1.manage-units" &&
            subject.user == "cremator") {
          return polkit.Result.AUTH_ADMIN_KEEP;
        }
      });
    '';
  };
}
