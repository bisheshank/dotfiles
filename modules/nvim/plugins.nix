{ pkgs, ... }:
{
  programs.nixvim = {
    plugins = {
      sleuth.enable = true;
      web-devicons.enable = true;
      fidget.enable = true;
      luasnip.enable = true;
      nvim-autopairs.enable = true;
      markdown-preview.enable = true;
      typst-vim.enable = true;
      typst-preview.enable = true;
      indent-blankline.enable = true;

      gitsigns = {
        enable = true;
        settings = {
          signs = {
            add.text = "+";
            change.text = "~";
            delete.text = "_";
            topdelete.text = "‾";
            changedelete.text = "~";
          };
          on_attach.__raw = ''
            function(bufnr)
              local gitsigns = require('gitsigns')
              local function map(mode, l, r, opts)
                opts = opts or {}
                opts.buffer = bufnr
                vim.keymap.set(mode, l, r, opts)
              end

              map('n', ']c', function()
                if vim.wo.diff then
                  vim.cmd.normal({ ']c', bang = true })
                else
                  gitsigns.nav_hunk('next')
                end
              end, { desc = 'Jump to next git [c]hange' })

              map('n', '[c', function()
                if vim.wo.diff then
                  vim.cmd.normal({ '[c', bang = true })
                else
                  gitsigns.nav_hunk('prev')
                end
              end, { desc = 'Jump to previous git [c]hange' })

              map('v', '<leader>hs', function()
                gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
              end, { desc = 'git [s]tage hunk' })
              map('v', '<leader>hr', function()
                gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
              end, { desc = 'git [r]eset hunk' })
              map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
              map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
              map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
              map('n', '<leader>hu', gitsigns.stage_hunk, { desc = 'git [u]ndo stage hunk' })
              map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
              map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
              map('n', '<leader>hb', gitsigns.blame_line, { desc = 'git [b]lame line' })
              map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })
              map('n', '<leader>hD', function()
                gitsigns.diffthis('@')
              end, { desc = 'git [D]iff against last commit' })
              map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line' })
              map('n', '<leader>tD', gitsigns.preview_hunk_inline, { desc = '[T]oggle git show [D]eleted' })
            end
          '';
        };
      };

      which-key = {
        enable = true;
        settings = {
          delay = 0;
          icons.mappings = true;
          spec = [
            { __unkeyed-1 = "<leader>c"; group = "[C]ode"; mode = [ "n" "x" ]; }
            { __unkeyed-1 = "<leader>d"; group = "[D]ocument"; }
            { __unkeyed-1 = "<leader>r"; group = "[R]ename"; }
            { __unkeyed-1 = "<leader>s"; group = "[S]earch"; }
            { __unkeyed-1 = "<leader>w"; group = "[W]orkspace"; }
            { __unkeyed-1 = "<leader>t"; group = "[T]oggle"; }
            { __unkeyed-1 = "<leader>h"; group = "Git [H]unk"; mode = [ "n" "v" ]; }
          ];
        };
      };

      telescope = {
        enable = true;
        extensions = {
          fzf-native.enable = true;
          ui-select.enable = true;
        };
      };

      todo-comments = {
        enable = true;
        settings.signs = false;
      };

      mini = {
        enable = true;
        modules = {
          ai = {
            n_lines = 500;
          };
          surround = { };
          statusline = {
            use_icons = true;
          };
        };
      };

      toggleterm = {
        enable = true;
        settings = {
          open_mapping = "[[<leader>\\]]";
          direction = "float";
        };
      };

      neo-tree = {
        enable = true;
        settings.filesystem.window.mappings."\\" = "close_window";
      };

      vimtex = {
        enable = true;
        texlivePackage = null;
        settings = {
          view_method = if pkgs.stdenv.hostPlatform.isDarwin then "sioyek" else "zathura";
        };
      };
    };

    extraPlugins = with pkgs.vimPlugins; [
      vim-racket
      dressing-nvim
    ];

    extraConfigLua = ''
      -- Mini statusline location formatting
      local statusline = require('mini.statusline')
      statusline.section_location = function()
        return '%2l:%-2v'
      end
    '';
  };
}
