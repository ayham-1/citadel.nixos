{...}: {
  flake.nixosModules.citadel-server-dashboard = {
    config,
    lib,
    pkgs,
    ...
  }: {
    services.homepage-dashboard = {
      enable = true;
      listenPort = 8082;
      allowedHosts = "127.0.0.1:8082,${config.citadel.server.hostName}";
      widgets = [
        {
          resources = {
            cpu = true;
            cputemp = true;
            memory = true;
            disk = "/";
            network = true;
            uptime = true;
          };
        }
        {
          datetime.format = {
            locale = "de";
            timeStyle = "long";
            dateStyle = "long";
          };
        }
        {
          openmeteo = {
            label = "Magdeburg";
            latitude = 52.1205;
            longitude = 11.6276;
            timezone = "Europe/Berlin";
            units = "metric";
            cache = 5;
          };
        }
      ];
      services = let
        cfg = config.citadel.server;
      in [
        {
          Apps =
            lib.optionals (cfg.enable && cfg.vaultwarden.enable) [
              {
                Vaultwarden = {
                  href = "https://${cfg.hostName}:${toString cfg.vaultwarden.httpsPort}";
                  siteMonitor = "http://127.0.0.1:${toString cfg.vaultwarden.port}";
                };
              }
            ]
            ++ lib.optionals (cfg.enable && cfg.gitea.enable) [
              {
                Gitea = {
                  href = "https://${cfg.hostName}:${toString cfg.gitea.httpsPort}";
                  siteMonitor = "http://127.0.0.1:${toString cfg.gitea.port}";
                };
              }
            ]
            ++ lib.optionals (cfg.enable && cfg.navidrome.enable) [
              {
                Music = [
                  {
                    Navidrome = {
                      href = "https://${cfg.hostName}:${toString cfg.navidrome.httpsPort}";
                      siteMonitor = "http://127.0.0.1:${toString cfg.navidrome.port}";
                    };
                  }
                ];
              }
            ]
            ++ lib.optionals (cfg.enable && cfg.beetsFlask.enable) [
              {
                Import = [
                  {
                    Beets.href = "https://${cfg.hostName}:${toString cfg.beetsFlask.httpsPort}";
                  }
                ];
              }
            ]
            ++ [
              {
                GlancesUI = {
                  href = "https://${cfg.hostName}:${toString cfg.glances.httpsPort}";
                };
              }
              {
                "Glances" = [
                  {
                    "CPU" = {
                      icon = "mdi-cpu-64-bit";
                      href = "https://${cfg.hostName}:${toString cfg.glances.httpsPort}";
                      siteMonitor = "http://127.0.0.1:${toString cfg.glances.port}";
                      widget = {
                        type = "glances";
                        version = 5;
                        url = "http://127.0.0.1:${toString cfg.glances.port}";
                        metric = "cpu";
                        chart = true;
                        pointsLimit = 20;
                        refreshInterval = 5000;
                      };
                    };
                  }
                  {
                    "Memory" = {
                      icon = "memory.png";
                      widget = {
                        type = "glances";
                        version = 5;
                        url = "http://127.0.0.1:${toString cfg.glances.port}";
                        metric = "memory";
                        chart = true;
                        pointsLimit = 20;
                        refreshInterval = 5000;
                      };
                    };
                  }
                  {
                    "Containers" = {
                      icon = "docker.png";
                      widget = {
                        type = "glances";
                        version = 5;
                        url = "http://127.0.0.1:${toString cfg.glances.port}";
                        metric = "containers";
                        chart = false;
                        refreshInterval = 5000;
                      };
                    };
                  }
                  {
                    "Processes" = {
                      icon = "mdi-application-cog";
                      widget = {
                        type = "glances";
                        version = 5;
                        url = "http://127.0.0.1:${toString cfg.glances.port}";
                        metric = "process";
                        chart = false;
                        refreshInterval = 5000;
                      };
                    };
                  }
                ];
              }
            ];
        }
      ];
    };

    # Password-protected access from the tailnet
    # The secret holds one line: DASH_HASH=<output of `caddy hash-password`>
    sops.secrets."caddy/env" = {};
    services.caddy = {
      enable = true;
      environmentFile = config.sops.secrets."caddy/env".path;
      virtualHosts."https://${config.citadel.server.hostName}:443".extraConfig = ''
        ${lib.optionalString (!lib.hasSuffix ".ts.net" config.citadel.server.hostName) "tls internal"}
        basic_auth {
          admin {$DASH_HASH}
        }
        reverse_proxy 127.0.0.1:8082
      '';
    };
    services.firewalld.zones.tailscale.ports = [
      {
        port = 443;
        protocol = "tcp";
      }
    ];
    #networking.firewall.interfaces.tailscale0.allowedTCPPorts = [8443];

    # Kiosk: unprivileged user with its own password
    sops.secrets."users/kiosk/password".neededForUsers = true;
    users.users.kiosk = {
      isNormalUser = true;
      group = "kiosk";
      hashedPasswordFile = config.sops.secrets."users/kiosk/password".path;
    };
    users.groups.kiosk = {};

    # "Kiosk dashboard" session on the login screen
    programs.uwsm.enable = true;
    programs.uwsm.waylandCompositors.kiosk = let
      browser = pkgs.writeShellScript "kiosk-browser" ''
        # tell uwsm the compositor is ready
        ${lib.getExe pkgs.uwsm} finalize
        exec ${lib.getExe pkgs.ungoogled-chromium} --ozone-platform=wayland \
          --kiosk --noerrdialogs http://127.0.0.1:8082
      '';
      session = pkgs.writeShellScript "kiosk-session" ''
        exec ${lib.getExe pkgs.cage} -d -s -- ${browser}
      '';
    in {
      prettyName = "Kiosk dashboard";
      comment = "Server dashboard only";
      binPath = "${session}";
    };

    # The browser may only open the dashboards
    programs.chromium = {
      enable = true;
      extraOpts = {
        URLBlocklist = ["*"];
        URLAllowlist = [
          "127.0.0.1:8082"
          "${config.citadel.server.hostName}:${toString config.citadel.server.glances.httpsPort}"
        ];
        DeveloperToolsAvailability = 2;
      };
    };

    # Never sleep
    systemd.targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };
  };
}
