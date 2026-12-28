{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.vm-tester = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      citadel-system-options
      citadel-core
      citadel-network
      citadel-audio

      citadel-machines-vm-test

      inputs.home-manager.nixosModules.home-manager
      citadel-users-ayham

      citadel-development

      citadel-feature-options

      citadel-feature-git
      citadel-feature-gpg
      citadel-feature-ssh
      citadel-feature-fish

      citadel-feature-kitty
      citadel-feature-vim

      citadel-feature-steam
      citadel-feature-kde-connect
    ];
  };
}
