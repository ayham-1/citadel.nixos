{lib, ...}: {
  flake.nixosModules.citadel-feature-options = {...}: {
    options.citadel.feature = {
      kdeconnect = {
        enable = lib.mkEnableOption "Citadel: enable KDE-Connect";
      };

      wm = {
        niri = {
          enable = lib.mkEnableOption "Citadel: enable KDE-Connect";
        };
      };
    };
  };
}
