{...}: {
  flake.nixosModules.citadel-audio = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      playerctl
      pavucontrol
      pulseaudioFull
      pipewire
      pulsemixer
      qpwgraph
    ];

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
