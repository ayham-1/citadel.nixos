{config, ...}: {
  flake.nixosModules.citadel-development = {
    pkgs,
    lib,
    ...
  }: {
    imports = [
      config.flake.nixosModules.citadel-nvf
    ];
    environment.systemPackages = with pkgs; [
      gcc
      gnumake
      cmake
      clang
      clang-tools
      gdb
      zig
      git-lfs
    ];

    programs.nvf = {
      enable = true;
      enableManpages = true;
    };
  };
}
