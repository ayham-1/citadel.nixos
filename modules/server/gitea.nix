{...}: {
  flake.nixosModules.citadel-server-gitea = {
    config,
    lib,
    ...
  }: let
    cfg = config.citadel.server;
    app = cfg.gitea;
    url = "${cfg.hostName}:${toString app.httpsPort}";
    dir = "${cfg.dataDir}/gitea";
  in {
    config = lib.mkIf (cfg.enable && app.enable) {
      citadel.server.accounts.gitea = app.uid;

      # Create the mount sources before Docker would create them as root
      systemd.tmpfiles.rules = [
        "d ${dir}/data 0700 gitea ${cfg.group} -"
        "d ${dir}/config 0700 gitea ${cfg.group} -"
      ];

      virtualisation.oci-containers.containers.gitea = {
        image = "docker.io/gitea/gitea:29.0-rootless";
        user = "${toString app.uid}:${toString cfg.gid}";
        ports = ["127.0.0.1:${toString app.port}:3000"];
        volumes = [
          "${dir}/data:/var/lib/gitea"
          "${dir}/config:/etc/gitea"
        ];
        environment = {
          USER = "git";
          GITEA__server__DOMAIN = cfg.hostName;
          GITEA__server__ROOT_URL = "https://${url}/";
          GITEA__server__DISABLE_SSH = "true";
          GITEA__service__DISABLE_REGISTRATION = lib.boolToString (!app.signupsAllowed);
        };
      };

      systemd.services.docker-gitea.unitConfig.RequiresMountsFor = dir;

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
