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

          zsh = {
            enable = lib.mkEnableOption "user: shell: enable zsh as default";
          };

          fish = {
            enable = lib.mkEnableOption "user: shell: enable fish as default";
          };

          kitty = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
          };

          wm = {
            niri = {
              enable = lib.mkEnableOption "Citadel: enable niri";
            };

            bars = {
              quickshell = {
                enable = lib.mkEnableOption "Citadel: enable quickshell";
              };
            };

            wallpaper = lib.mkOption {
              type = lib.types.str;
              default = "../../../assets/wallpaper.png";
            };
          };

          gpg = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
            key = lib.mkOption {
              type = lib.types.str;
              default = "";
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

          kdeconnect = {
            enable = lib.mkEnableOption "user: enable kdeconnect service";
          };

          ssh = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };

            authorizedKeys = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
              description = "SSH public keys authorized to log in as this user.";
            };

            hosts = lib.mkOption {
              type = lib.types.attrsOf (lib.types.submodule {
                options = {
                  hostname = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                  };
                  user = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                  };
                  identityFile = lib.mkOption {
                    type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                    default = null;
                  };
                  identitiesOnly = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                  };
                  extraOptions = lib.mkOption {
                    type = lib.types.attrsOf lib.types.str;
                    default = {};
                  };
                };
              });
              default = {};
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
