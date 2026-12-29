{...}: {
  flake.nixosModules.citadel-server-glances = {
    config,
    lib,
    ...
  }: let
    cfg = config.citadel.server;
    app = cfg.glances;
    url = "${cfg.hostName}:${toString app.httpsPort}";
    dir = "${cfg.dataDir}/glances";
  in {
    config = lib.mkIf (cfg.enable && app.enable) {
      citadel.server.accounts.glances = app.uid;

      virtualisation.oci-containers.containers.glances = {
        image = "docker.io/nicolargo/glances:5.0.0.1-full"; # or "latest-full"
        ports = ["127.0.0.1:${toString app.port}:61208"];
        volumes = [
          #"${dir}:/etc/glances:ro"
          "/var/run/docker.sock:/var/run/docker.sock:ro"
          "/etc/os-release:/etc/os-release:ro"
        ];
        environment = {
          GLANCES_OPT = "-w -B 0.0.0.0"; # web UI + API on port 61208
          TZ = "Europe/Berlin";
        };
        extraOptions = [
          "--pid=host"
        ];
      };

      systemd.services.docker-glances.unitConfig.RequiresMountsFor = dir;

      services.caddy.virtualHosts."https://${url}".extraConfig = ''
        ${lib.optionalString (!lib.hasSuffix ".ts.net" cfg.hostName) "tls internal"}
        reverse_proxy 127.0.0.1:${toString app.port} {
          header_up X-Real-IP {remote_host}
        }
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
