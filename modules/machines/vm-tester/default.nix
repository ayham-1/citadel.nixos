{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.vm-tester = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      citadel-core
      citadel-network
      citadel-audio

      citadel-machines-vm-test

      inputs.home-manager.nixosModules.home-manager
      citadel-users-ayham

      citadel-features-git
      citadel-features-gpg
      citadel-features-ssh

      citadel-features-kitty

      citadel-development
    ];
  };
}
