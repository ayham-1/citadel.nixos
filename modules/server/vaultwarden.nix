{...}: {
  flake.nixosModules.citadel-server-vaultwarden = {
    config,
    lib,
    ...
  }: let
    cfg = config.citadel.server;
    app = cfg.vaultwarden;
    url = "${cfg.hostName}:${toString app.httpsPort}";
    dir = "${cfg.dataDir}/vaultwarden";
  in {
    config = lib.mkIf (cfg.enable && app.enable) {
      citadel.server.accounts.vaultwarden = app.uid;

      virtualisation.oci-containers.containers.vaultwarden = {
        image = "docker.io/vaultwarden/server:1.38.0";
        user = "${toString app.uid}:${toString cfg.gid}";
        ports = ["127.0.0.1:${toString app.port}:8080"];
        volumes = ["${dir}:/data"];
        environment = {
          ROCKET_PORT = "8080";
          DOMAIN = "https://${url}";
          SIGNUPS_ALLOWED = lib.boolToString app.signupsAllowed;
        };
      };

      systemd.services.docker-vaultwarden.unitConfig.RequiresMountsFor = dir;

      services.caddy.virtualHosts."https://${url}".extraConfig = ''
        ${lib.optionalString (!lib.hasSuffix ".ts.net" cfg.hostName) "tls internal"}
        reverse_proxy 127.0.0.1:${toString app.port} {
          header_up X-Real-IP {remote_host}
        }
      '';
      #networking.firewall.interfaces.tailscale0.allowedTCPPorts = [app.httpsPort];
      services.firewalld.zones.tailscale.ports = [
        {
          port = app.httpsPort;
          protocol = "tcp";
        }
      ];
    };
  };
}
