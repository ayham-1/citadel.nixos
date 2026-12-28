{self, ...}: {
  flake.nixosModules.citadel-users-ayham = {
    imports = [
      self.nixosModules.citadel-user-options
      (self.factory.desktop-user {
        username = "ayham";
      })
    ];

    config = {
      citadel.users.ayham = {
        description = "ayham's account";

        kitty.enable = true;

        fish.enable = true;

        wm = {
          niri.enable = true;
          bars.quickshell.enable = true;
          wallpaper = ../../../assets/wallpaper.png;
        };

        gpg = {
          enable = true;
          key = "41FE9D7D43999B0A0344E4F4900E1E1A3E142065";
        };

        git = {
          enable = true;
          name = "ayham-1";
          email = "me@ayham.xyz";
          key = "8C38DD3A3030F8AEB8A9A2BC783F6DE277DA7BFF";
        };

        ssh = {
          enable = true;

          authorizedKeys = [
            "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBEuye7nS9bwj75Io0XnlEjyKJvX7g5zmQh2vuI2hVZ2AAAABHNzaDo= yubikey-global-ssh"
          ];

          hosts = {
            "git" = {
              hostname = "github.com";
              user = "git";
              identitiesOnly = true;
            };
            "code.ovgu" = {
              hostname = "code.ovgu.de";
              user = "git";
              identitiesOnly = true;
            };
          };
        };
      };
    };
  };
}
