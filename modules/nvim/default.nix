{ ... }:
{
  imports = [
    ./keymaps.nix
    ./lsp.nix
    ./plugins.nix
  ];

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
  };
}
