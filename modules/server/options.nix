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

      music = {
        dir = mkOption {
          type = types.str;
          default = "/data/server/music";
          description = "music library";
        };
        owner = mkOption {
          type = types.str;
          default = "cremator";
          description = "User who adds files to the library.";
        };
        group = mkOption {
          type = types.str;
          default = "citadel-music";
        };
        gid = mkOption {
          type = types.int;
          default = 860;
        };
      };

      navidrome = {
        enable = mkEnableOption "Citadel: Navidrome";
        uid = mkOption {
          type = types.int;
          default = 853;
        };
        port = mkOption {
          type = types.port;
          default = 4533;
        };
        httpsPort = mkOption {
          type = types.port;
          default = 9004;
        };
      };

      octoFiesta = {
        enable = mkEnableOption "Citadel: Octo-Fiesta";
        uid = mkOption {
          type = types.int;
          default = 854;
        };
        port = mkOption {
          type = types.port;
          default = 8085;
        };
        httpsPort = mkOption {
          type = types.port;
          default = 9005;
        };
        storageMode = mkOption {
          type = types.enum ["Cache" "Permanent"];
          default = "Permanent";
        };
      };

      beetsFlask = {
        enable = mkEnableOption "Citadel: beets-flask music importer";
        uid = mkOption {
          type = types.int;
          default = 855;
        };
        port = mkOption {
          type = types.port;
          default = 5001;
        };
        httpsPort = mkOption {
          type = types.port;
          default = 9006;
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
