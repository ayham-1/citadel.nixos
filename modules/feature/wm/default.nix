{inputs, ...}: {
  flake.nixosModules.citadel-feature-wm = {
    config,
    pkgs,
    ...
  }: {
    imports = [
      inputs.stylix.nixosModules.stylix
    ];

    # default options for all users
    config = {
      # theme
      stylix = {
        enable = true;
        polarity = "dark";
        image = ../../../assets/wallpaper.png;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/gruber.yaml";
        fonts = {
          serif = config.stylix.fonts.monospace;
          sansSerif = config.stylix.fonts.monospace;
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
          monospace = {
            package = pkgs.inconsolata;
            name = "Inconsolata";
          };
        };
        cursor = {
          package = pkgs.vanilla-dmz;
          name = "DMZ-Black";
          size = 24;
        };
        icons = {
          enable = true;
          package = pkgs.papirus-icon-theme;
          dark = "Papirus-Dark";
          light = "Papirus-Light";
        };
      };

      programs.uwsm = {
        enable = true;
        waylandCompositors = {
          sway = {
            prettyName = "Sway";
            comment = "Sway compositor managed by UWSM";
            binPath = "/run/current-system/sw/bin/sway";
          };
          niri = {
            prettyName = "Niri";
            comment = "Niri compositor managed by UWSM";
            binPath = "/run/current-system/sw/bin/niri-session";
          };
        };
      };

      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings = {
          default_session = {
            command = "${pkgs.tuigreet}/bin/tuigreet --background matrix --time --battery --asterisks --user-menu --sessions /run/current-system/sw/share/wayland-sessions";
            user = "greeter";
          };
        };
      };
    };
  };
}
