{self, ...}: {
  flake.nixosModules.citadel-server = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.citadel.server;
  in {
    imports = with self.nixosModules; [
      citadel-server-options
      citadel-server-gitea
      citadel-server-vaultwarden
      citadel-server-glances
      citadel-server-beets-flask
      citadel-server-navidrome
      citadel-server-octo-fiesta
    ];

    config = lib.mkIf cfg.enable {
      virtualisation.docker = {
        enable = true;
        autoPrune.enable = true;
      };
      virtualisation.oci-containers.backend = "docker";
      services.caddy.enable = true;
      services.tailscale.permitCertUid = "caddy";

      users.groups.${cfg.group}.gid = cfg.gid;
      users.groups.${cfg.music.group}.gid = cfg.music.gid;

      # One locked account per application. Reachable only with run0.
      users.users =
        lib.mapAttrs (name: uid: {
          inherit uid;
          isSystemUser = true;
          group = cfg.group;
          home = "${cfg.dataDir}/${name}";
          shell = pkgs.bashInteractive;
          hashedPassword = "!";
        })
        cfg.accounts;

      services.openssh.settings.DenyGroups = [cfg.group];

      # 0700 keeps applications out of each other's data despite the shared group
      systemd.tmpfiles.rules =
        [
          "d ${cfg.dataDir} 0755 root root -"
          # group-writable only when beets-flask manages it
          "d ${cfg.music.dir} ${
            if cfg.beetsFlask.enable
            then "2770"
            else "2750"
          } ${cfg.music.owner} ${cfg.music.group} -"
        ]
        ++ lib.concatMap (name: [
          "d ${cfg.dataDir}/${name} 0700 ${name} ${cfg.group} -"
          "Z ${cfg.dataDir}/${name} - ${name} ${cfg.group} -"
        ]) (lib.attrNames cfg.accounts);
    };
  };
}
