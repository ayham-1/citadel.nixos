{lib, ...}: {
  flake.nixosModules.citadel-system-options = {...}: {
    options.citadel.system = {
      sshd = {
        enable = lib.mkEnableOption "Citadel: ssh server";
      };
      tailscale = {
        enable = lib.mkEnableOption "Citadel: Tailscale Network";
      };
    };
  };
}
