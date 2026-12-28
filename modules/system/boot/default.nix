{self, ...}: {
  flake.nixosModules.citadel-boot = {lib, ...}: let
    modules = with self.nixosModules; [
      citadel-boot-disks-uefi-encrypted
    ];
  in {
    imports = modules;

    boot = {
      loader = {
        timeout = lib.mkDefault 0;
      };

      plymouth = {
        enable = lib.mkForce true;
        theme = lib.mkForce "tribar";
      };

      # Enable "Silent boot"
      consoleLogLevel = 3;
      kernelParams = [
        "quiet"
        "rd.udev.log_level=3"
        "rd.systemd.show_status=auto"
      ];
    };
  };
}
