{...}: {
  flake.nixosModules.citadel-network-tailscale = {
    config,
    lib,
    pkgs,
    ...
  }: {
    config = lib.mkIf config.citadel.system.tailscale.enable {
      services = {
        tailscale = {
          enable = true;
          authKeyFile = "/etc/tailscale.key";
        };
      };

      sops.secrets."private_keys/tailscale" = {
        mode = "0400";
        path = "/etc/tailscale.key";
      };
    };
  };
}
