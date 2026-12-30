{...}: {
  flake.nixosModules.citadel-server-beets-flask = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.citadel.server;
    app = cfg.beetsFlask;
    url = "${cfg.hostName}:${toString app.httpsPort}";
    state = "${cfg.dataDir}/beets-flask";
    inbox = "${cfg.dataDir}/beets-inbox";

    # JSON is valid YAML
    beetsConfig = pkgs.writeText "beets.yaml" (builtins.toJSON {
      directory = "/music/library";
      library = "/config/beets/library.db";
      plugins = ["musicbrainz"];
      import = {
        copy = true; # keeps the upload until you delete it, and allows undo
        move = false;
        write = true;
      };
      paths = {
        default = "$albumartist/$album%aunique{}/$track $title";
        singleton = "Singles/$artist/$title";
        comp = "Compilations/$album%aunique{}/$track $title";
      };
    });

    guiConfig = pkgs.writeText "beets-flask.yaml" (builtins.toJSON {
      gui = {
        terminal.enabled = false; # no shell from the browser
        inbox.folders.uploads = {
          name = "Uploads";
          path = "/music/inbox";
          autotag = "preview"; # suggest matches, you confirm the import
        };
      };
    });
  in {
    config = lib.mkIf (cfg.enable && app.enable) {
      citadel.server.accounts.beets-flask = app.uid;
      users.users.beets-flask.extraGroups = [cfg.music.group];

      systemd.tmpfiles.rules = ["d ${inbox} 2770 beets-flask ${cfg.music.group} -"];

      virtualisation.oci-containers.containers.beets-flask = {
        image = "docker.io/metasauce/beets-flask:v2.0.0";
        # the image starts as root, then drops to these IDs itself (no `user =` here)
        ports = ["127.0.0.1:${toString app.port}:5001"];
        environment = {
          USER_ID = toString app.uid;
          GROUP_ID = toString cfg.music.gid;
          EXTRA_GROUPS = "${cfg.music.group}:${toString cfg.music.gid}";
        };
        volumes = [
          "${state}:/config"
          "${inbox}:/music/inbox"
          "${cfg.music.dir}:/music/library"
        ];
      };

      # Rewrite the settings from Nix on every start
      systemd.services.docker-beets-flask.preStart = lib.mkAfter ''
        own="-o ${toString app.uid} -g ${toString cfg.gid}"
        install -d -m 0700 $own ${state}/beets ${state}/beets-flask
        install -m 0600 $own ${beetsConfig} ${state}/beets/config.yaml
        install -m 0600 $own ${guiConfig} ${state}/beets-flask/config.yaml
      '';

      # beets-flask has no login of its own, so Caddy provides one
      sops.secrets."caddy/env" = {};
      services.caddy = {
        environmentFile = config.sops.secrets."caddy/env".path;
        virtualHosts."https://${url}".extraConfig = ''
          ${lib.optionalString (!lib.hasSuffix ".ts.net" cfg.hostName) "tls internal"}
          basic_auth {
            admin {$DASH_HASH}
          }
          reverse_proxy 127.0.0.1:${toString app.port}
        '';
      };

      services.firewalld.zones.tailscale.ports = [
        {
          port = app.httpsPort;
          protocol = "tcp";
        }
      ];
    };
  };
}
