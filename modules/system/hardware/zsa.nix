{lib, ...}: {
  flake.nixosModules.citadel-core-hardware-zsa = {
    config,
    pkgs,
    ...
  }: {
    config = lib.mkIf config.citadel.system.hardware.zsa.enable {
      hardware.keyboard.zsa.enable = true;
      environment.systemPackages = with pkgs; [
        wally-cli
        keymapp
      ];
    };
  };
}
