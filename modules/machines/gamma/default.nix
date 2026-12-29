{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.gamma = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      citadel-system-options
      citadel-system-security
      citadel-core
      citadel-network
      citadel-audio

      citadel-machines-gamma
      citadel-boot

      inputs.home-manager.nixosModules.home-manager
      citadel-users-ayham

      citadel-development

      citadel-feature-options

      citadel-feature-git
      citadel-feature-gpg
      citadel-feature-ssh
      citadel-feature-fish
      citadel-feature-fastfetch

      citadel-feature-kitty
      citadel-feature-vim

      citadel-feature-librewolf

      citadel-feature-kde-connect

      citadel-feature-wm
      citadel-feature-wm-niri
      citadel-feature-wm-bars-quickshell

      citadel-server
      citadel-server-dashboard
    ];
  };
}
