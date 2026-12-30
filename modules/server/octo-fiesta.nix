{...}: {
  flake.nixosModules.citadel-server-octo-fiesta = {
    config,
    lib,
    ...
  }: let
    cfg = config.citadel.server;
    app = cfg.octoFiesta;
    url = "${cfg.hostName}:${toString app.httpsPort}";
    downloads = "${cfg.dataDir}/octo-fiesta-downloads";
  in {
    config = lib.mkIf (cfg.enable && app.enable) {
      assertions = [
        {
          assertion = cfg.navidrome.enable;
          message = "citadel.server.octoFiesta needs navidrome to be enabled.";
        }
      ];

      citadel.server.accounts.octo-fiesta = app.uid;
      systemd.tmpfiles.rules = ["d ${downloads} 2750 octo-fiesta ${cfg.music.group} -"];

      # Qobuz__UserAuthToken=... and Qobuz__UserId=...
      sops.secrets."octo-fiesta/env".restartUnits = ["docker-octo-fiesta.service"];

      virtualisation.oci-containers.containers.octo-fiesta = {
        image = "ghcr.io/v1ck3s/octo-fiesta:v0.12";
        user = "${toString app.uid}:${toString cfg.gid}";
        dependsOn = ["navidrome"];
        # host network so it can reach Navidrome on loopback; it listens on loopback only
        extraOptions = ["--network=host" "--group-add=${toString cfg.music.gid}"];
        volumes = ["${downloads}:/app/downloads"];
        environmentFiles = [config.sops.secrets."octo-fiesta/env".path];
        environment = {
          ASPNETCORE_URLS = "http://127.0.0.1:${toString app.port}";
          Subsonic__Url = "http://127.0.0.1:${toString cfg.navidrome.port}";
          Subsonic__MusicService = "Qobuz";
          Subsonic__StorageMode = app.storageMode;
          Subsonic__DownloadMode = "Track";
          Library__DownloadPath = "/app/downloads";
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
