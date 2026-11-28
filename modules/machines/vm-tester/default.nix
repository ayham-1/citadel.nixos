{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.vm-test = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      citadel-core
      citadel-network
      citadel-audio

      citadel-machines-vm-test
    ];
  };
}
