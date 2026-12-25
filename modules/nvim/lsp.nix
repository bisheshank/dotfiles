{ lib, pkgs, ... }:
{
  programs.nixvim = {
    plugins = {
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

      lint = {
        enable = true;
        lintersByFt = {
          markdown = [ "markdownlint" ];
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
          nix
          python
          query
          rust
          typescript
          vim
          vimdoc
        ];
        indent = {
          enable = true;
        }
        // lib.optionalAttrs (lib.versionAtLeast lib.version "26.11") {
          disable = [ "ruby" ];
        };
        settings = {
          highlight = {
            enable = true;
            additional_vim_regex_highlighting = [ "ruby" ];
          };
        };
      };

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
    };

    extraPackages = with pkgs; [
      stylua
      delve
      markdownlint-cli
    ];

    extraConfigLua = ''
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
