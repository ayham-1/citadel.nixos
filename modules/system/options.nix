{lib, ...}: {
  flake.nixosModules.citadel-system-options = {config, ...}: {
    options.citadel.system = {
      sshd = {
        enable = lib.mkEnableOption "Citadel: ssh server";
      };

      tailscale = {
        enable = lib.mkEnableOption "Citadel: Tailscale Network";
      };

      hardware = {
        zsa = {
          enable = lib.mkEnableOption "Citadel: ZSA Keyboards";
        };
      };

      core = {
        allowedUnfree = {
          enable = lib.mkEnableOption "Citadel: do have unfree";
          packages = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            example = [];
            description = "List of unfree package names allowed on the system.";
          };
        };

        lockOnYubikeyDisconnect = lib.mkEnableOption "Citadel: lock on yubikey disconnect";
      };
    };

    config = lib.mkIf config.citadel.system.core.allowedUnfree.enable {
      nixpkgs.config.allowUnfreePredicate = pkg:
        builtins.elem (lib.getName pkg) config.citadel.system.core.allowedUnfree.packages;
    };
  };
}
