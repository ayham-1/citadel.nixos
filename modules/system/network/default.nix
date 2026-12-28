{self, ...}: {
  flake.nixosModules.citadel-network = {pkgs, ...}: let
    modules = with self.nixosModules; [
      citadel-network-tailscale
      citadel-network-firewall
      citadel-network-wlans
      citadel-network-lans
      citadel-network-sshd
    ];
  in {
    imports = modules;

    networking = {
      networkmanager = {
        enable = true;
        dns = "none";
        plugins = with pkgs; [
          networkmanager-openvpn
        ];

        ethernet.macAddress = "random";

        wifi = {
          macAddress = "random";
          powersave = false;
        };
      };

      nameservers = ["1.1.1.1" "8.8.8.8"];

      nftables.enable = true;
    };

    programs.nm-applet = {
      enable = true;
    };

    systemd.services.NetworkManager-wait-online.enable = false;
    systemd.network.wait-online.enable = false;
    boot.initrd.systemd.network.wait-online.enable = false;
  };
}
