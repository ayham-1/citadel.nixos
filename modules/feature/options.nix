{lib, ...}: {
  flake.nixosModules.citadel-feature-options = {...}: {
    options.citadel.feature = {
      kdeconnect = {
        enable = lib.mkEnableOption "Citadel: enable KDE-Connect";
      };
      fastfetch = {
        enable = lib.mkEnableOption "Citadel: enable fastfetch";
      };
      steam = {
        enable = lib.mkEnableOption "Citadel: enable steam";
      };
    };
  };
}
