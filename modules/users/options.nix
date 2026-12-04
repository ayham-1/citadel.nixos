{
  lib,
  inputs,
  ...
}: {
  flake.nixosModules.citadel-user-options = {...}: {
    options.citadel.users = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          description = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };

          gpg = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
          };

          git = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
            name = lib.mkOption {
              type = lib.types.str;
              default = "";
            };
            email = lib.mkOption {
              type = lib.types.str;
              default = "";
            };
            key = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
          };
        };
      });
      default = {};
    };

    # default options for all users
    config = {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = null;

        sharedModules = [
          inputs.niri.homeModules.niri
        ];
      };
    };
  };
}
