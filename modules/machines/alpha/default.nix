{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.alpha = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      citadel-system-options
      citadel-system-security
      citadel-core
      citadel-network
      citadel-audio

      citadel-machines-alpha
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
      citadel-feature-tmux

      citadel-feature-librewolf

      citadel-feature-steam
      citadel-feature-kde-connect

      citadel-feature-wm
      citadel-feature-wm-niri
      citadel-feature-wm-bars-quickshell
    ];
  };
}
