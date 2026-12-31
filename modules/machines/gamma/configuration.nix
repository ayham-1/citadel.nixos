{...}: {
  flake.nixosModules.citadel-machines-gamma = {pkgs, ...}: {
    nixpkgs.hostPlatform = "x86_64-linux";

    networking.hostName = "gamma";

    citadel = {
      lans = {
        home.enable = true;
      };

      feature = {
        kdeconnect.enable = true;
        fastfetch.enable = true;
      };

      system = {
        sshd.enable = true;
        tailscale.enable = true;

        core = {
          lockOnYubikeyDisconnect = true;
        };
      };

      disk.encrypted.uefi = {
        enable = true;
        device = "/dev/sda";
      };

      server = {
        enable = true;
        hostName = "gamma.gentoo-leaffish.ts.net";

        vaultwarden.enable = true;
        vaultwarden.signupsAllowed = true;

        gitea.enable = true;
        gitea.signupsAllowed = true;

        glances.enable = true;

        beetsFlask.enable = true;
        navidrome.enable = true;
        octoFiesta.enable = true;
      };
    };
  };
}
