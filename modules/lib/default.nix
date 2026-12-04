{inputs, ...}: let
  myLib =
    inputs.nixpkgs.lib.extend (final: prev: {
    });
in {
  flake.lib = myLib;
}
