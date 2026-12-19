{inputs, ...}: {
  flake.nixosModules.citadel-nvf = {
    pkgs,
    lib,
    ...
  }: {
    imports = [
      inputs.nvf.nixosModules.default
    ];

    programs.nvf.settings = {
      vim = {
        theme = {
          enable = true;
          style = "darker";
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

        mini = {
          indentscope.enable = true;
        };

        visuals = {
          fidget-nvim.enable = true;
          rainbow-delimiters.enable = true;
        };

        utility = {
          oil-nvim = {
            enable = true;
            gitStatus.enable = true;
          };
          outline = {
            aerial-nvim.enable = true;
          };
          sleuth.enable = true;
          smart-splits.enable = true;
          undotree.enable = true;
          images = {
            image-nvim = {
              enable = true;
              setupOpts = {
                backend = "kitty";
              };
            };
            img-clip = {
              enable = true;
            };
          };
        };

        formatter = {conform-nvim.enable = true;};
        binds = {whichKey.enable = true;};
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

        debugger = {
          nvim-dap = {
            enable = true;
            ui.enable = true;
            presets.codelldb.enable = true;
          };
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

        notes = {
          neorg = {
            enable = true;
            treesitter.enable = true;
            setupOpts.load = {
              "core.defaults" = {};
              "core.concealer" = {};
              "core.dirman" = {
                config = {
                  workspaces.notes = "/data/src/notes/";
                  default_workspace = "notes";
                  index = "index.norg";
                };
              };
            };
          };
        };

        projects.project-nvim.enable = true;

        extraPlugins = with pkgs.vimPlugins; {
          vimwiki = {
            package = vimwiki;
          };
        };

        luaConfigPost = ''
          -- Configure VimWiki settings using standard global variables
          vim.g.vimwiki_list = {
            {
              path = '/data/src/vimwiki/',
              syntax = 'markdown',
              ext = '.md',
            }
          }

          -- Prevent VimWiki from overriding all markdown files outside of your wiki directory
          vim.g.vimwiki_global_ext = 0
        '';
      };
    };
  };
}
