{
  lib,
  username,
  ...
}: {
  options = {
    citadel.users.${username} = {
      description = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "User account description.";
      };

      git = {
        enable = lib.mkEnableOption "user: enable git";
        key = lib.mkOption {
          type = lib.types.str;
          default = "";
        };
        name = lib.mkOption {
          type = lib.types.str;
          default = "";
        };
        email = lib.mkOption {
          type = lib.types.str;
          default = "";
        };
      };

      gpg = {
        enable = lib.mkEnableOption "user: enable gpg";
        key = lib.mkOption {
          type = lib.types.str;
          default = "";
        };
      };

      obsidian.enable = lib.mkEnableOption "Citadel: Enables Obsidian userconfig";
    };
  };
}
