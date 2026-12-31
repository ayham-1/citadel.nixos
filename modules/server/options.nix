{...}: {
  flake.nixosModules.citadel-server-options = {
    lib,
    config,
    ...
  }: let
    inherit (lib) mkEnableOption mkOption types literalExpression;
    cfg = config.citadel.server;

    # Fixed slot per name, used for UIDs/GIDs and ports.
    # Disabled services leave gaps. Never renumber or reuse a slot.
    offsets = {
      server = 0; # shared primary group
      gitea = 1;
      glances = 2;
      navidrome = 3;
      octoFiesta = 4;
      beetsFlask = 5;
      vaultwarden = 6;
      music = 10; # music group
    };

    # Option whose default is cfg.<base> + offsets.<name>
    mkAuto = type: base: name: description:
      mkOption {
        inherit type description;
        default = cfg.${base} + offsets.${name};
        defaultText = literalExpression "config.citadel.server.${base} + ${toString offsets.${name}}";
      };

    # Options shared by every service
    mkService = name: label: {
      enable = mkEnableOption "Citadel: ${label}";
      uid = mkAuto types.int "baseId" name "UID of the ${label} user.";
      port = mkAuto types.port "basePort" name "Local port of the container.";
      httpsPort = mkAuto types.port "baseHttpsPort" name "LAN port served by Caddy.";
    };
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

      baseId = mkOption {
        type = types.int;
        default = 850;
        description = "Start of the UID/GID range.";
      };
      basePort = mkOption {
        type = types.port;
        default = 8082;
        description = "Start of the local port range.";
      };
      baseHttpsPort = mkOption {
        type = types.port;
        default = 9001;
        description = "Start of the LAN HTTPS port range.";
      };

      group = mkOption {
        type = types.str;
        default = "citadel-server";
        description = "Primary group of all application users.";
      };
      gid = mkAuto types.int "baseId" "server" "GID of the shared group.";

      # Filled in by the application modules, not by hosts
      accounts = mkOption {
        type = types.attrsOf types.int;
        default = {};
        internal = true;
        description = "Application user name to fixed UID.";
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
        gid = mkAuto types.int "baseId" "music" "GID of the music group.";
      };

      gitea =
        mkService "gitea" "Gitea"
        // {
          signupsAllowed = mkOption {
            type = types.bool;
            default = false;
          };
        };

      glances = mkService "glances" "Glances";

      navidrome = mkService "navidrome" "Navidrome";

      octoFiesta =
        mkService "octoFiesta" "Octo-Fiesta"
        // {
          storageMode = mkOption {
            type = types.enum ["Cache" "Permanent"];
            default = "Permanent";
          };
        };

      beetsFlask = mkService "beetsFlask" "beets-flask music importer";

      vaultwarden =
        mkService "vaultwarden" "Vaultwarden"
        // {
          signupsAllowed = mkOption {
            type = types.bool;
            default = false;
          };
        };
    };
  };
}
