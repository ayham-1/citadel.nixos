{...}: {
  flake.nixosModules.citadel-server-options = {lib, ...}: let
    inherit (lib) mkEnableOption mkOption types;
  in {
    options.citadel.server = {
      enable = mkEnableOption "Citadel: self-hosted applications";

      hostName = mkOption {
        type = types.str;
        default = "gamma";
        description = "LAN name that Caddy serves the applications on.";
      };
      dataDir = mkOption {
        type = types.str;
        default = "/data/server";
      };
      group = mkOption {
        type = types.str;
        default = "citadel-server";
        description = "Primary group of all application users.";
      };
      gid = mkOption {
        type = types.int;
        default = 850;
      };

      # Filled in by the application modules, not by hosts
      accounts = mkOption {
        type = types.attrsOf types.int;
        default = {};
        internal = true;
        description = "Application user name to fixed UID.";
      };

      glances = {
        enable = mkEnableOption "Citadel: Glances";
        uid = mkOption {
          type = types.int;
          default = 852;
        };
        port = mkOption {
          type = types.port;
          default = 8084;
          description = "Local port of the container.";
        };
        httpsPort = mkOption {
          type = types.port;
          default = 9003;
          description = "LAN port served by Caddy.";
        };
      };

      vaultwarden = {
        enable = mkEnableOption "Citadel: Vaultwarden";
        uid = mkOption {
          type = types.int;
          default = 851;
        };
        port = mkOption {
          type = types.port;
          default = 8083;
          description = "Local port of the container.";
        };
        httpsPort = mkOption {
          type = types.port;
          default = 9002;
          description = "LAN port served by Caddy.";
        };
        signupsAllowed = mkOption {
          type = types.bool;
          default = false;
        };
      };
    };
  };
}
