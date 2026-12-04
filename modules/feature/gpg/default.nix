{lib, ...}: {
  flake.nixosModules.citadel-features-gpg = {
    config,
    pkgs,
    ...
  }: {
    home-manager.users = lib.mkMerge (
      lib.mapAttrsToList (
        username: userCfg:
          lib.mkIf userCfg.gpg.enable {
            ${username} = {
              programs.gpg = {
                enable = true;
                mutableKeys = true;

                scdaemonSettings = {
                  disable-ccid = true;
                  pcsc-shared = true;
                };
              };

              services.gpg-agent = {
                enable = true;
                enableBashIntegration = true;
                enableSshSupport = true;
                enableExtraSocket = true;
                grabKeyboardAndMouse = true;
                pinentry.package = pkgs.pinentry-curses;
                sshKeys = [config.citadel.users.${username}.gpg.key];
              };

              hardware.gpgSmartcards.enable = true;
              services = {
                pcscd.enable = true;
                udev.packages = with pkgs; [
                  yubikey-personalization
                  libu2f-host
                ];
              };

              home.packages = with pkgs; [
                gnupg
                pinentry-curses
                yubikey-manager
              ];
            };
          }
      )
      config.citadel.users
    );
  };
}
