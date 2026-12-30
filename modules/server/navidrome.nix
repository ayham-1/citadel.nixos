{...}: {
  flake.nixosModules.citadel-server-navidrome = {
    config,
    lib,
    ...
  }: let
    cfg = config.citadel.server;
    app = cfg.navidrome;
    url = "${cfg.hostName}:${toString app.httpsPort}";
  in {
    config = lib.mkIf (cfg.enable && app.enable) {
      citadel.server.accounts.navidrome = app.uid;
      users.users.navidrome.extraGroups = [cfg.music.group];

      virtualisation.oci-containers.containers.navidrome = {
        image = "docker.io/deluan/navidrome:0.66.0";
        user = "${toString app.uid}:${toString cfg.gid}";
        ports = ["127.0.0.1:${toString app.port}:4533"];
        extraOptions = ["--group-add=${toString cfg.music.gid}"];
        volumes =
          [
            "${cfg.dataDir}/navidrome:/data"
            "${cfg.music.dir}:/music/library:ro"
          ]
          # only permanent downloads belong in the library
          ++ lib.optional (cfg.octoFiesta.enable && cfg.octoFiesta.storageMode == "Permanent")
          "${cfg.dataDir}/octo-fiesta-downloads:/music/octo-fiesta:ro";
        environment = {
          ND_DATAFOLDER = "/data";
          ND_MUSICFOLDER = "/music";
          ND_SCANNER_SCHEDULE = "1h";
        };
      };

      services.caddy.virtualHosts."https://${url}".extraConfig = ''
        ${lib.optionalString (!lib.hasSuffix ".ts.net" cfg.hostName) "tls internal"}
        reverse_proxy 127.0.0.1:${toString app.port}
      '';

      services.firewalld.zones.tailscale.ports = [
        {
          port = app.httpsPort;
          protocol = "tcp";
        }
      ];
    };
  };
}
