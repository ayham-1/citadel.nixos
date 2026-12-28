{lib, ...}: {
  flake.nixosModules.citadel-system-options = {...}: {
    options.citadel.system = {
      sshd = {
        enable = lib.mkEnableOption "Citadel: ssh server";
      };
    };
  };
}
