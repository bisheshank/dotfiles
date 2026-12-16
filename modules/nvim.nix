{ pkgs, lib, ... }:
{
  programs.nixvim = {
    enable = true;
    nixpkgs.useGlobalPackages = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    globals = {
      mapleader = " ";
      maplocalleader = " ";
      have_nerd_font = true;
    };

    clipboard.register = "unnamedplus";

    opts = {
      number = true;
      mouse = "a";
      showmode = false;
      breakindent = true;
      undofile = true;
      ignorecase = true;
      smartcase = true;
      signcolumn = "yes";
      updatetime = 250;
      timeoutlen = 300;
      splitright = true;
      splitbelow = true;
      list = true;
      listchars = {
        tab = "» ";
        trail = "·";
        nbsp = "␣";
      };
      inccommand = "split";
      cursorline = true;
      scrolloff = 10;
      termguicolors = true;
      completeopt = "menu,menuone,noinsert";
    };

    filetype.extension = {
      cnf = "dimacs";
      icnf = "icnf";
      p = "tptp";
      smt = "smt2";
      smt2 = "smt2";
      zf = "zf";
      qmd = "markdown";
      rk = "racket";
    };

    colorschemes.rose-pine = {
      enable = true;
      settings = {
        variant = "dawn";
        dark_variant = "dawn";
        dim_inactive_windows = false;
        extend_background_behind_borders = true;
        styles = {
          bold = true;
          italic = false;
          transparency = true;
        };
      };
    };

    autoGroups = {
      kickstart-highlight-yank.clear = true;
    };

    autoCmd = [
      {
        event = [ "TextYankPost" ];
        desc = "Highlight when yanking (copying) text";
        group = "kickstart-highlight-yank";
        callback.__raw = ''
          function()
            vim.highlight.on_yank()
          end
        '';
      }
    ];

    keymaps = [
      # Search highlight clear
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<CR>";
      }

      # Diagnostics
      {
        mode = "n";
        key = "<leader>e";
        action.__raw = "vim.diagnostic.open_float";
        options.desc = "Open diagnostic [E]rror list";
      }
      {
        mode = "n";
        key = "<leader>q";
        action.__raw = "vim.diagnostic.setloclist";
        options.desc = "Open diagnostic [Q]uickfix list";
      }

      # Exit terminal mode
      {
        mode = "t";
        key = "<Esc><Esc>";
        action = "<C-\\><C-n>";
        options.desc = "Exit terminal mode";
      }

      # Split navigation
      {
        mode = "n";
        key = "<C-h>";
        action = "<C-w><C-h>";
        options.desc = "Move focus to the left window";
      }
      {
        mode = "n";
        key = "<C-l>";
        action = "<C-w><C-l>";
        options.desc = "Move focus to the right window";
      }
      {
        mode = "n";
        key = "<C-j>";
        action = "<C-w><C-j>";
        options.desc = "Move focus to the lower window";
      }
      {
        mode = "n";
        key = "<C-k>";
        action = "<C-w><C-k>";
        options.desc = "Move focus to the upper window";
      }

      # Neo-tree
      {
        mode = "n";
        key = "\\";
        action = ":Neotree reveal<CR>";
        options = {
          desc = "NeoTree reveal";
          silent = true;
        };
      }

      # Format buffer (Conform)
      {
        mode = [ "n" "v" ];
        key = "<leader>f";
        action.__raw = ''
          function()
            require('conform').format({ async = true, lsp_format = 'fallback' })
          end
        '';
        options.desc = "[F]ormat buffer";
      }

      # Telescope
      {
        mode = "n";
        key = "<leader>sh";
        action.__raw = "function() require('telescope.builtin').help_tags() end";
        options.desc = "[S]earch [H]elp";
      }
      {
        mode = "n";
        key = "<leader>sk";
        action.__raw = "function() require('telescope.builtin').keymaps() end";
        options.desc = "[S]earch [K]eymaps";
      }
      {
        mode = "n";
        key = "<leader>sf";
        action.__raw = "function() require('telescope.builtin').find_files() end";
        options.desc = "[S]earch [F]iles";
      }
      {
        mode = "n";
        key = "<leader>ss";
        action.__raw = "function() require('telescope.builtin').builtin() end";
        options.desc = "[S]earch [S]elect Telescope";
      }
      {
        mode = "n";
        key = "<leader>sw";
        action.__raw = "function() require('telescope.builtin').grep_string() end";
        options.desc = "[S]earch current [W]ord";
      }
      {
        mode = "n";
        key = "<leader>sg";
        action.__raw = "function() require('telescope.builtin').live_grep() end";
        options.desc = "[S]earch by [G]rep";
      }
      {
        mode = "n";
        key = "<leader>sd";
        action.__raw = "function() require('telescope.builtin').diagnostics() end";
        options.desc = "[S]earch [D]iagnostics";
      }
      {
        mode = "n";
        key = "<leader>sr";
        action.__raw = "function() require('telescope.builtin').resume() end";
        options.desc = "[S]earch [R]esume";
      }
      {
        mode = "n";
        key = "<leader>s.";
        action.__raw = "function() require('telescope.builtin').oldfiles() end";
        options.desc = "[S]earch Recent Files (\".\" for repeat)";
      }
      {
        mode = "n";
        key = "<leader><leader>";
        action.__raw = "function() require('telescope.builtin').buffers() end";
        options.desc = "[ ] Find existing buffers";
      }
      {
        mode = "n";
        key = "<leader>/";
        action.__raw = ''
          function()
            require('telescope.builtin').current_buffer_fuzzy_find(
              require('telescope.themes').get_dropdown({
                winblend = 10,
                previewer = false,
              })
            )
          end
        '';
        options.desc = "[/] Fuzzily search in current buffer";
      }
      {
        mode = "n";
        key = "<leader>s/";
        action.__raw = ''
          function()
            require('telescope.builtin').live_grep({
              grep_open_files = true,
              prompt_title = 'Live Grep in Open Files',
            })
          end
        '';
        options.desc = "[S]earch [/] in Open Files";
      }
      {
        mode = "n";
        key = "<leader>sn";
        action.__raw = ''
          function()
            require('telescope.builtin').find_files({ cwd = vim.fn.expand('~/dev/dotfiles') })
          end
        '';
        options.desc = "[S]earch [N]ix dotfiles";
      }

      # Debug (DAP)
      {
        mode = "n";
        key = "<F5>";
        action.__raw = "function() require('dap').continue() end";
        options.desc = "Debug: Start/Continue";
      }
      {
        mode = "n";
        key = "<F1>";
        action.__raw = "function() require('dap').step_into() end";
        options.desc = "Debug: Step Into";
      }
      {
        mode = "n";
        key = "<F2>";
        action.__raw = "function() require('dap').step_over() end";
        options.desc = "Debug: Step Over";
      }
      {
        mode = "n";
        key = "<F3>";
        action.__raw = "function() require('dap').step_out() end";
        options.desc = "Debug: Step Out";
      }
      {
        mode = "n";
        key = "<leader>b";
        action.__raw = "function() require('dap').toggle_breakpoint() end";
        options.desc = "Debug: Toggle Breakpoint";
      }
      {
        mode = "n";
        key = "<leader>B";
        action.__raw = "function() require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: ')) end";
        options.desc = "Debug: Set Breakpoint";
      }
      {
        mode = "n";
        key = "<F7>";
        action.__raw = "function() require('dapui').toggle() end";
        options.desc = "Debug: See last session result";
      }
    ];

    plugins = {
      sleuth.enable = true;
      web-devicons.enable = true;
      fidget.enable = true;
      luasnip.enable = true;
      nvim-autopairs.enable = true;
      flutter-tools.enable = true;
      markdown-preview.enable = true;
      typst-vim.enable = true;
      typst-preview.enable = true;
      indent-blankline.enable = true;
      dap.enable = true;
      dap-go.enable = true;

      dap-ui = {
        enable = true;
        settings = {
          icons = {
            expanded = "▾";
            collapsed = "▸";
            current_frame = "*";
          };
          controls.icons = {
            pause = "⏸";
            play = "▶";
            step_into = "⏎";
            step_over = "⏭";
            step_out = "⏮";
            step_back = "b";
            run_last = "▶▶";
            terminate = "⏹";
            disconnect = "⏏";
          };
        };
      };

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

      lazydev = {
        enable = true;
        settings.library = [
          {
            path = "\${3rd}/luv/library";
            words = [ "vim%.uv" ];
          }
        ];
      };

      lsp = {
        enable = true;
        servers = {
          lua_ls = {
            enable = true;
            settings.Lua.completion.callSnippet = "Replace";
          };
          racket_langserver = {
            enable = true;
            package = null;
            cmd = [ "racket" "-l" "racket-langserver" ];
            filetypes = [ "racket" "plait" ];
          };
        };
        keymaps = {
          lspBuf = {
            "<leader>rn" = {
              action = "rename";
              desc = "LSP: [R]e[n]ame";
            };
            "<leader>ca" = {
              action = "code_action";
              desc = "LSP: [C]ode [A]ction";
            };
            "gD" = {
              action = "declaration";
              desc = "LSP: [G]oto [D]eclaration";
            };
          };
          extra = [
            {
              key = "gd";
              action.__raw = "function() require('telescope.builtin').lsp_definitions() end";
              options.desc = "LSP: [G]oto [D]efinition";
            }
            {
              key = "gr";
              action.__raw = "function() require('telescope.builtin').lsp_references() end";
              options.desc = "LSP: [G]oto [R]eferences";
            }
            {
              key = "gI";
              action.__raw = "function() require('telescope.builtin').lsp_implementations() end";
              options.desc = "LSP: [G]oto [I]mplementation";
            }
            {
              key = "<leader>D";
              action.__raw = "function() require('telescope.builtin').lsp_type_definitions() end";
              options.desc = "LSP: Type [D]efinition";
            }
            {
              key = "<leader>ds";
              action.__raw = "function() require('telescope.builtin').lsp_document_symbols() end";
              options.desc = "LSP: [D]ocument [S]ymbols";
            }
            {
              key = "<leader>ws";
              action.__raw = "function() require('telescope.builtin').lsp_dynamic_workspace_symbols() end";
              options.desc = "LSP: [W]orkspace [S]ymbols";
            }
          ];
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          notify_on_error = false;
          format_on_save.__raw = ''
            function(bufnr)
              local disable_filetypes = { c = true, cpp = true }
              local lsp_format_opt
              if disable_filetypes[vim.bo[bufnr].filetype] then
                lsp_format_opt = 'never'
              else
                lsp_format_opt = 'fallback'
              end
              return {
                timeout_ms = 500,
                lsp_format = lsp_format_opt,
              }
            end
          '';
          formatters_by_ft = {
            lua = [ "stylua" ];
          };
        };
      };

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          snippet.expand = "function(args) require('luasnip').lsp_expand(args.body) end";
          completion.completeopt = "menu,menuone,noinsert";
          mapping = {
            "<C-n>" = "cmp.mapping.select_next_item()";
            "<C-p>" = "cmp.mapping.select_prev_item()";
            "<C-b>" = "cmp.mapping.scroll_docs(-4)";
            "<C-f>" = "cmp.mapping.scroll_docs(4)";
            "<C-y>" = "cmp.mapping.confirm({ select = true })";
            "<C-Space>" = "cmp.mapping.complete({})";
            "<C-l>" = ''
              cmp.mapping(function()
                local luasnip = require('luasnip')
                if luasnip.expand_or_locally_jumpable() then
                  luasnip.expand_or_jump()
                end
              end, { 'i', 's' })
            '';
            "<C-h>" = ''
              cmp.mapping(function()
                local luasnip = require('luasnip')
                if luasnip.locally_jumpable(-1) then
                  luasnip.jump(-1)
                end
              end, { 'i', 's' })
            '';
          };
          sources = [
            { name = "lazydev"; group_index = 0; }
            { name = "nvim_lsp"; }
            { name = "luasnip"; }
            { name = "path"; }
            { name = "nvim_lsp_signature_help"; }
          ];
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

      treesitter = {
        enable = true;
        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          bash
          c
          cpp
          diff
          go
          html
          lua
          luadoc
          markdown
          markdown_inline
          python
          query
          rust
          typescript
          vim
          vimdoc
        ];
        indent = {
          enable = true;
          disable = [ "ruby" ];
        };
        settings = {
          highlight = {
            enable = true;
            additional_vim_regex_highlighting = [ "ruby" ];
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

      lint = {
        enable = true;
        lintersByFt = {
          markdown = [ "markdownlint" ];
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
      tokyonight-nvim
      dressing-nvim
    ];

    extraPackages = with pkgs; [
      stylua
      delve
      markdownlint-cli
    ];

    extraConfigLua = ''
      -- Mini statusline location formatting
      local statusline = require('mini.statusline')
      statusline.section_location = function()
        return '%2l:%-2v'
      end

      -- Autopairs + nvim-cmp integration
      local cmp_autopairs = require('nvim-autopairs.completion.cmp')
      require('cmp').event:on('confirm_done', cmp_autopairs.on_confirm_done())

      -- DAP UI auto-open/close listeners
      local dap = require('dap')
      local dapui = require('dapui')
      dap.listeners.after.event_initialized['dapui_config'] = dapui.open
      dap.listeners.before.event_terminated['dapui_config'] = dapui.close
      dap.listeners.before.event_exited['dapui_config'] = dapui.close

      -- Diagnostic display configuration
      vim.diagnostic.config({
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        },
        virtual_text = {
          source = 'if_many',
          spacing = 2,
          format = function(diagnostic)
            return diagnostic.message
          end,
        },
      })

      -- LSP document highlight and inlay hint toggle
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-extras', { clear = true }),
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if not client then
            return
          end

          local function supports(method)
            if vim.fn.has('nvim-0.11') == 1 then
              return client:supports_method(method, event.buf)
            end
            return client.supports_method(method, { bufnr = event.buf })
          end

          if supports(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds({ group = 'kickstart-lsp-highlight', buffer = event2.buf })
              end,
            })
          end

          if supports(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            vim.keymap.set('n', '<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, { buffer = event.buf, desc = 'LSP: [T]oggle Inlay [H]ints' })
          end
        end,
      })

      -- Only run nvim-lint in modifiable buffers
      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = vim.api.nvim_create_augroup('kickstart-lint', { clear = true }),
        callback = function()
          if vim.opt_local.modifiable:get() then
            require('lint').try_lint()
          end
        end,
      })
    '';
  };
}
