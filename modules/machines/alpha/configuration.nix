{...}: {
  flake.nixosModules.citadel-machines-alpha = {pkgs, ...}: {
    nixpkgs.hostPlatform = "x86_64-linux";

    networking.hostName = "alpha";

    citadel = {
      lans = {
        home.enable = true;
      };

      feature = {
        kdeconnect.enable = true;
        fastfetch.enable = true;
        steam.enable = true;
      };

      system = {
        sshd.enable = true;
        tailscale.enable = true;
      };

      disk.encrypted.uefi = {
        enable = true;
        device = "/dev/sda";
      };
    };
  };
}
