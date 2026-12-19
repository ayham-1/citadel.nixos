{...}: {
  config.flake.factory.desktop-user = {username}: {
    config,
    lib,
    pkgs,
    ...
  }: {
    config = lib.mkMerge [
      {
        sops.secrets."users/${username}/password".neededForUsers = true;

        programs.fish.enable = true;

        users.users.${username} = {
          isNormalUser = true;
          description = config.citadel.users.${username}.description;

          extraGroups = ["networkmanager" "audio" "video" "seat" "input"];

          hashedPasswordFile = config.sops.secrets."users/${username}/password".path;

          openssh.authorizedKeys.keys = [
            "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBEuye7nS9bwj75Io0XnlEjyKJvX7g5zmQh2vuI2hVZ2AAAABHNzaDo= yubikey-global-ssh"
          ];

          shell = pkgs.fish;
        };

        hardware.gpgSmartcards.enable = true;
        services = {
          pcscd.enable = true;
          udev.packages = with pkgs; [
            yubikey-personalization
            libu2f-host
          ];
        };

        home-manager.users.${username} = {
          programs.home-manager.enable = true;

          home = {
            username = "${username}";
            homeDirectory = "/home/${username}";
            stateVersion = "26.05";
          };

          systemd.user.startServices = "sd-switch";
          services.network-manager-applet.enable = true;

          gtk.enable = true;
          qt.enable = true;

          xdg = {
            enable = true;
            userDirs = {
              enable = true;
              desktop = "$HOME/desk";
              documents = "$HOME/dox";
              download = "$HOME/.cache/dl";
              extraConfig = {XDG_MISC_DIR = "$HOME/misc";};
              music = "$HOME/muz";
              pictures = "$HOME/pix";
              publicShare = "$HOME/pub";
              templates = "$HOME/templ";
              videos = "$HOME/vidz";
            };
            mimeApps = {
              defaultApplications = {
                "application/pdf" = ["zathura.desktop"];
                "image/*" = ["sxiv.desktop"];
                "video/png" = ["mpv.desktop"];
                "video/jpg" = ["mpv.desktop"];
                "video/*" = ["mpv.desktop"];
                "image/png" = ["sxiv.desktop"];
                "image/jpeg" = ["sxiv.desktop"];
                "image/gif" = ["sxiv.desktop"];
                "image/webp" = ["sxiv.desktop"];
                "image/bmp" = ["sxiv.desktop"];
                "image/tiff" = ["sxiv.desktop"];
              };

              associations.added = {
                "image/png" = ["sxiv.desktop"];
                "image/jpeg" = ["sxiv.desktop"];
                "image/gif" = ["sxiv.desktop"];
                "image/webp" = ["sxiv.desktop"];
              };
            };
          };

          programs.fish = {
            enable = true;

            interactiveShellInit = ''
              #set fish_greeting # Disable greeting
            '';

            shellAliases = {
              ll = "ls -la";
              gs = "git status";
            };

            plugins = [
              {
                name = "z";
                src = pkgs.fishPlugins.z.src;
              }
            ];
          };
        };
      }
    ];
  };
}
