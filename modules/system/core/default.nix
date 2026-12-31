{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.citadel-core = {
    config,
    pkgs,
    lib,
    ...
  }: let
    modules = with self.nixosModules; [
      citadel-core-motd
      citadel-core-users
      citadel-core-nix-settings
      citadel-core-locale
      citadel-core-fonts
      citadel-core-impermanence
    ];
  in {
    imports = [inputs.sops-nix.nixosModules.sops] ++ modules;

    options = {
      citadel.allowedUnfree = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Citadel: List of unfree package names allowed by active modules.";
      };
    };

    config = {
      boot.tmp.useTmpfs = true;

      programs.bash.completion.enable = true;
      programs.zsh.enableCompletion = true;

      services.earlyoom = {
        enable = true;
        enableNotifications = true;
      };

      environment.systemPackages = with pkgs; [
        age
        btop
        cheat
        curlWithGnuTls
        dfc
        disko
        file
        gvfs
        htop
        iftop
        inotify-tools
        iotop
        jq
        killall
        libnotify
        lsof
        lz4
        macchanger
        mkpasswd
        neovim
        nettools
        nh
        nixos-anywhere
        pass
        pwgen
        rsync
        sops
        ssh-to-age
        sshfs
        strace
        tcpdump
        tealdeer
        tmux
        tree
        unzip
        usbutils
        vim
        wget
        whois
        xz
        zip

        libreoffice
        bitwarden-desktop
        bitwarden-cli
        texliveFull
        zathura
        thunar
        supersonic
        eduvpn-client
        fzf
      ];

      # perfect is no one
      services.flatpak.enable = true;

      # common sops config
      sops = {
        defaultSopsFile = "/persistent/etc/sops/secrets.yaml";
        defaultSopsFormat = "yaml";
        validateSopsFiles = false;
        age = {
          # needs to be copied into the install machine with the secrets.yaml
          keyFile = "/persistent/etc/sops/keys.txt";
          generateKey = false;
        };
      };

      system = {
        stateVersion = "26.04";

        nixos = {
          variantName = "The Citadel Linux Distro";
        };
      };
    };
  };
}
