{
  inputs,
  self,
  ...
}: {
  imports = [inputs.flake-parts.flakeModules.modules];

  # NixOS hosts
  flake.nixosModules.citadel-nvf = {
    imports = [inputs.nvf.nixosModules.default];

    programs.nvf = {
      enable = true;
      settings.imports = [self.modules.nvf.default];
    };
  };

  # nix run .#ide
  perSystem = {pkgs, ...}: {
    packages.ide =
      (inputs.nvf.lib.neovimConfiguration {
        inherit pkgs;
        modules = [self.modules.nvf.default];
      }).neovim;
  };

  # the config itself, shared by both
  flake.modules.nvf.default = {
    pkgs,
    lib,
    ...
  }: {
    vim = {
      theme = {
        enable = true;
        style = "dark";
        name = lib.mkForce "gruber-darker";
      };

      spellcheck = {
        enable = true;
        languages = ["en" "de"];
      };

      statusline.lualine.enable = true;
      telescope.enable = true;

      treesitter.enable = true;
      autocomplete.nvim-cmp.enable = true;

      clipboard = {
        enable = true;
        providers.wl-copy.enable = true;
        registers = "unnamedplus";
      };

      lsp = {
        enable = true;
        formatOnSave = true;
        lspconfig.enable = true;
        lspkind.enable = true;
        lspsaga.enable = true;
      };

      mini.indentscope.enable = true;

      visuals = {
        fidget-nvim.enable = true;
        rainbow-delimiters.enable = true;
      };

      utility = {
        oil-nvim = {
          enable = true;
          gitStatus.enable = true;
        };
        outline.aerial-nvim.enable = true;
        sleuth.enable = true;
        smart-splits.enable = true;
        undotree.enable = true;
        images = {
          image-nvim = {
            enable = true;
            setupOpts.backend = "kitty";
          };
          img-clip.enable = true;
        };
      };

      formatter.conform-nvim.enable = true;
      binds.whichKey.enable = true;
      diagnostics.enable = true;
      dashboard.startify.enable = true;
      filetree.neo-tree.enable = true;
      comments.comment-nvim.enable = true;

      git = {
        enable = true;
        git-conflict.enable = true;
      };

      options = {
        tabstop = 4;
        shiftwidth = 4;
        expandtab = true;
        autoindent = true;
      };

      debugger.nvim-dap = {
        enable = true;
        ui.enable = true;
        presets.codelldb.enable = true;
      };

      languages = {
        enableTreesitter = true;
        enableFormat = true;
        enableDAP = true;

        nix.enable = true;
        nix.format.enable = true;
        rust.enable = true;
        zig.enable = true;
        clang.enable = true;
        xml.enable = true;
        bash.enable = true;
        markdown.enable = true;
        cmake.enable = true;
        html.enable = true;
        css.enable = true;
        asciidoc.enable = true;

        python = {
          enable = true;
          lsp.servers = ["pyright"];
        };
      };

      notes.neorg = {
        enable = true;
        treesitter.enable = true;
        setupOpts.load = {
          "core.defaults" = {};
          "core.concealer" = {};
          "core.dirman".config = {
            # falls back to ~/notes on other machines
            workspaces.notes = lib.generators.mkLuaInline ''
              vim.fn.isdirectory("/data/src/notes") == 1 and "/data/src/notes" or vim.fn.expand("~/notes")
            '';
            default_workspace = "notes";
            index = "index.norg";
          };
        };
      };

      projects.project-nvim.enable = true;

      extraPlugins.vimwiki.package = pkgs.vimPlugins.vimwiki;

      luaConfigPost = ''
        -- VimWiki, falling back to ~/vimwiki on other machines
        local wiki = "/data/src/vimwiki/"
        if vim.fn.isdirectory(wiki) == 0 then
          wiki = vim.fn.expand("~/vimwiki/")
        end
        vim.g.vimwiki_list = {
          { path = wiki, syntax = "markdown", ext = ".md" },
        }

        -- Don't treat markdown files outside the wiki as wiki files
        vim.g.vimwiki_global_ext = 0
      '';
    };
  };
}
