{...}: {
  flake.nixosModules.citadel-machines-vm-test = {pkgs, ...}: {
    nixpkgs.hostPlatform = "x86_64-linux";

    fileSystems."/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
    };
    boot.loader.grub.device = "nodev";

    # Optional test user so you can log in inside the VM
    users.users.testuser = {
      isNormalUser = true;
      group = "testuser";
      extraGroups = ["networkmanager"];
      initialPassword = "test";
    };
    users.groups.testuser = {};

    virtualisation.vmVariant = {
      virtualisation = {
        memorySize = 2048;
        cores = 4;
      };
    };

    citadel = {
      lans = {
        home.enable = true;
      };
    };
  };
}
