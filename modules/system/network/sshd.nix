{lib, ...}: {
  flake.nixosModules.citadel-network-sshd = {config, ...}: {
    config = lib.mkIf config.citadel.system.sshd.enable {
      services.openssh = {
        enable = true;
        settings.LogLevel = "VERBOSE";
        settings.PasswordAuthentication = false;
        settings.KbdInteractiveAuthentication = false;
        settings.PermitRootLogin = "no";
        settings.X11Forwarding = true;
      };
    };
  };
}
