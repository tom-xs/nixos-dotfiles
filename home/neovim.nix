{
  config,
  pkgs,
  themeVariant,
  ...
}:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    extraPackages = with pkgs; [
      nodejs_22
      ripgrep
      fd
      xclip
      lazygit
      lua-language-server
      nil
      nixd
      rust-analyzer
      elixir-ls
      gopls
      clang-tools
      nixfmt
      stylua
      prettierd
      shfmt
      black
      rustfmt
      elixir
      go
      delve
      gofumpt
      gotools
      sqls
      dockerfile-language-server
      hadolint
      pyright
      ruff
      typescript-language-server
      kotlin-language-server
      ktlint
      clojure
      clojure-lsp
      clj-kondo
      gleam
    ];

    plugins = with pkgs.vimPlugins; [
      everforest
      (pkgs.vimUtils.buildVimPlugin {
        name = "lualine-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "nvim-lualine";
          repo = "lualine.nvim";
          rev = "221ce6b2d999187044529f49da6554a92f740a96";
          hash = "sha256-6PjGu30Ed4/e/HQ3mIFQuUOxcCiti/71jjlMsjN7EoA=";
        };
      })
      indent-blankline-nvim
      nvim-web-devicons
      (pkgs.vimUtils.buildVimPlugin {
        name = "project-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "ahmedkhalf";
          repo = "project.nvim";
          rev = "8c6bad7d22eef1b71144b401c9f74ed01526a4fb";
          hash = "sha256-avV3wMiDbraxW4mqlEsKy0oeewaRj9Q33K8NzWoaptU=";
        };
      })
      trouble-nvim
      vim-illuminate
      leap-nvim
      vim-tmux-navigator
      telescope-nvim
      telescope-ui-select-nvim
      plenary-nvim
      neo-tree-nvim
      nui-nvim
      which-key-nvim
      gitsigns-nvim
      todo-comments-nvim
      lazygit-nvim
      nvim-treesitter.withAllGrammars
      nvim-autopairs
      nvim-surround
      vim-sleuth
      conform-nvim
      nvim-lspconfig
      nvim-cmp
      cmp-nvim-lsp
      cmp-buffer
      cmp-path
      cmp-cmdline
      luasnip
      cmp_luasnip
      friendly-snippets
      lspkind-nvim
      cmp-nvim-lsp-signature-help
      cmp-treesitter
      copilot-lua
      conjure
      cmp-conjure
      nvim-paredit
    ];

    initLua = ''
      -- ====================
      -- General Settings
      -- ====================
      vim.opt.number = true
      vim.opt.relativenumber = true
      vim.opt.shiftwidth = 2
      vim.opt.clipboard = "unnamedplus"
      vim.opt.termguicolors = true
      vim.g.mapleader = " "
      vim.opt.colorcolumn = "100"
      vim.opt.scrolloff = 10

      -- Smart Search
      vim.opt.ignorecase = true 
      vim.opt.smartcase = true  

      -- Go Indentation
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "go",
        callback = function()
          vim.opt_local.tabstop = 4
          vim.opt_local.shiftwidth = 4
          vim.opt_local.softtabstop = 4
          vim.opt_local.expandtab = false
        end,
      })

      vim.g.everforest_background = 'hard'
      vim.g.everforest_enable_italic = 1
      vim.g.everforest_ui_contrast = 'high'
      vim.o.background = '${themeVariant}'
      vim.cmd('colorscheme everforest')

      -- Diagnostics
      vim.diagnostic.config({
        virtual_text = { prefix = '●', source = "if_many" },
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
      })

      -- Treesitter
      vim.api.nvim_create_autocmd("FileType", {
        callback = function() pcall(vim.treesitter.start) end,
      })

      -- Project
      require("project_nvim").setup({
        detection_methods = { "pattern" },
        patterns = { ".git", "_darcs", ".hg", ".bzr", ".svn", "flake.nix", "mix.exs", "deps.edn", "gleam.toml" },
      })
      require('telescope').load_extension('projects')
      require('telescope').load_extension('ui-select')

      -- Leap
      vim.keymap.set({'n', 'x', 'o'}, 's',  '<Plug>(leap-forward)')
      vim.keymap.set({'n', 'x', 'o'}, 'S',  '<Plug>(leap-backward)')
      vim.keymap.set({'n', 'x', 'o'}, 'gs', '<Plug>(leap-from-window)')

      -- Smart gx
      vim.keymap.set("n", "gx", function()
        local path = vim.fn.expand("<cfile>")
        if path:match("https?://") or path:match("www%.") then
          vim.ui.open(path)
        else
          if vim.fn.filereadable(path) == 1 then vim.cmd("edit " .. path)
          else vim.notify("File not found: " .. path, vim.log.levels.WARN) end
        end
      end, { desc = "Smart gx" })

      -- Formatting
      require("conform").setup({
          formatters_by_ft = {
              lua = { "stylua" },
              nix = { "nixfmt" },
              javascript = { "prettierd" },
              typescript = { "prettierd" },
              css = { "prettierd" },
              html = { "prettierd" },
              json = { "prettierd" },
              sh = { "shfmt" },
              rust = { "rustfmt" },
              python = { "black", "ruff" },
              elixir = { "mix" },
              go = { "gofumpt", "goimports" },
              c = { "clang-format" },
              cpp = { "clang-format" },
              dockerfile = { "hadolint" },
              kotlin = { "ktlint" },
              gleam = { "gleam" },
          },
          format_on_save = { timeout_ms = 500, lsp_fallback = true },
      })

      require("nvim-autopairs").setup()
      -- In Clojure ' quotes a form ('(1 2 3)), so don't auto-close it
      for _, rule in ipairs(require("nvim-autopairs").get_rules("'")) do
        rule.not_filetypes = vim.list_extend(rule.not_filetypes or {}, { "clojure" })
      end

      require("nvim-paredit").setup()
      require("nvim-surround").setup()
      require("todo-comments").setup()
      require("ibl").setup()
      require("trouble").setup()

      -- Gitsigns
      require('gitsigns').setup({
        signs = {
          add          = { text = '│' },
          change       = { text = '│' },
          delete       = { text = '_' },
          topdelete    = { text = '‾' },
          changedelete = { text = '~' },
          untracked    = { text = '┆' },
        },
        signcolumn = true,
        watch_gitdir = { follow_files = true },
        auto_attach = true,
      })

      require('lualine').setup({
          options = { theme = 'everforest' }
      })

      -- Neo-Tree
      require("neo-tree").setup({
          close_if_last_window = true,
          window = { width = 25 },
          filesystem = { 
              hijack_netrw_behavior = "disabled",
              filtered_items = {
                  visible = true,
                  hide_dotfiles = false,
                  hide_gitignored = false,
              },
          },
      })

      -- ====================
      -- Keybindings & Which-Key
      -- ====================
      local wk = require("which-key")
      local builtin = require('telescope.builtin')
      wk.setup({ preset = "modern" })
      wk.add({
          { "<leader>f", group = "Find/Files" },
          { "<leader>ff", builtin.find_files, desc = "Find File" },
          { "<leader>fg", builtin.live_grep, desc = "Live Grep" },
          { "<leader>fb", builtin.buffers, desc = "Find Buffer" },
          { "<leader>fp", ":Telescope projects<CR>", desc = "Switch Project" },
          { "<leader>ft", ":TodoTelescope<CR>", desc = "Find Todos" },
          
          { "<leader>c", group = "Code" },
          { "<leader>cf", function() require("conform").format({ async = true }) end, desc = "Format File" },
          { "<leader>ca", vim.lsp.buf.code_action, desc = "Code Action" },
          { "<leader>cr", vim.lsp.buf.rename, desc = "Rename Variable" },
          { "<leader>cd", vim.lsp.buf.definition, desc = "Go to Definition" },
          
          { "<leader>x", group = "Diagnostics" },
          { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Project Diagnostics" },
          { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics" },
          { "<leader>xt", function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end, desc = "Toggle Diagnostics" },
          
          { "<leader>g", group = "Git" },
          { "<leader>gg", ":LazyGit<CR>", desc = "Open LazyGit" },
          { "<leader>gj", ":Gitsigns next_hunk<CR>", desc = "Next Hunk" },
          { "<leader>gk", ":Gitsigns prev_hunk<CR>", desc = "Prev Hunk" },
          { "<leader>gs", ":Gitsigns stage_hunk<CR>", desc = "Stage Hunk" },
          { "<leader>gr", ":Gitsigns reset_hunk<CR>", desc = "Reset Hunk" },
          { "<leader>gp", ":Gitsigns preview_hunk<CR>", desc = "Preview Hunk" },
          { "<leader>gb", ":Gitsigns blame_line<CR>", desc = "Blame Line (Popup)" },
          
          { "<leader>a", group = "AI (Copilot)" },
          { "<leader>ae", ":Copilot enable<CR>", desc = "Enable Copilot" },
          { "<leader>ad", ":Copilot disable<CR>", desc = "Disable Copilot" },
          { "<leader>at", function() 
            local cmp = require('cmp')
            if cmp.visible() then cmp.abort() 
            else cmp.complete() end
          end, desc = "Toggle Autocomplete" },

          { "<leader>e", ":Neotree toggle<CR>", desc = "Toggle Explorer" },
          { "<leader>q", ":q<CR>", desc = "Quit" },
          { "<leader>w", ":w<CR>", desc = "Save" },
      })

      vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = "LSP Hover Info" })
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = "Go to Definition" })

      -- ====================
      -- Ergonomic Remaps
      -- ====================
      vim.keymap.set({'n', 'i', 'c'}, '<M-m>', '<CR>', { desc = "Alt-Enter" })
      vim.keymap.set('i', 'jj', '<Esc>', { desc = "Quick Escape" })
      vim.keymap.set('i', 'jk', '<Esc>', { desc = "Quick Escape" })
      vim.keymap.set({'n', 'i', 'v'}, '<C-s>', '<cmd>w<cr><esc>', { desc = "Save File" })
      vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = "Clear Highlights" })

      -- Tmux Navigation
      vim.g.tmux_navigator_no_mappings = 1
      vim.keymap.set({'n', 't'}, '<M-h>', '<cmd>TmuxNavigateLeft<cr>')
      vim.keymap.set({'n', 't'}, '<M-j>', '<cmd>TmuxNavigateDown<cr>')
      vim.keymap.set({'n', 't'}, '<M-k>', '<cmd>TmuxNavigateUp<cr>')
      vim.keymap.set({'n', 't'}, '<M-l>', '<cmd>TmuxNavigateRight<cr>')

      -- Copilot
      require('copilot').setup({
        suggestion = {
          enabled = true,
          auto_trigger = true,
          debounce = 75,
          keymap = {
            accept = false,
            accept_word = false,
            accept_line = false,
            next = "<M-]>",
            prev = "<M-[>",
            dismiss = "<C-]>",
          },
        },
        filetypes = {
          yaml = false,
          hcl = false,
          properties = false,
          clojure = false, -- Advent of Code: no AI help
        },
      })

      -- LSP & CMP
      local capabilities = require('cmp_nvim_lsp').default_capabilities()
      local servers = { "lua_ls", "nil_ls", "nixd", "rust_analyzer", "pyright", "elixirls", "gopls", "clangd", "sqls", "gleam", "docker_compose_language_service", "dockerfilels", "ts_ls", "kotlin_language_server", "clojure_lsp" }

      for _, lsp in ipairs(servers) do
          if vim.lsp.config then
              vim.lsp.config(lsp, { capabilities = capabilities })
              vim.lsp.enable(lsp)
          else
              require('lspconfig')[lsp].setup({ capabilities = capabilities })
          end
      end

      local pyright_opts = {
          capabilities = capabilities,
          settings = {
              python = {
                  analysis = {
                      typeCheckingMode = "basic",
                      autoSearchPaths = true,
                      useLibraryCodeForTypes = true,
                      diagnosticMode = "workspace",
                  }
              }
          }
      }

      if vim.lsp.config then
          vim.lsp.config("pyright", pyright_opts)
          vim.lsp.enable("pyright")
      else
          require('lspconfig').pyright.setup(pyright_opts)
      end

      local cmp = require('cmp')
      local luasnip = require('luasnip')
      local lspkind = require('lspkind')
      local copilot_suggestion = require('copilot.suggestion')
      require("luasnip.loaders.from_vscode").lazy_load()

      cmp.setup({
          snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
          formatting = {
              format = lspkind.cmp_format({ mode = 'symbol_text', maxwidth = 50 })
          },
          mapping = cmp.mapping.preset.insert({
              ['<C-b>'] = cmp.mapping.scroll_docs(-4),
              ['<C-f>'] = cmp.mapping.scroll_docs(4),
              ['<C-Space>'] = cmp.mapping.complete(),
              ['<CR>'] = cmp.mapping(function(fallback)
                  if cmp.visible() then
                      cmp.confirm({ select = true })
                  else
                      fallback()
                  end
              end, { 'i', 's' }),
              
              ['<Tab>'] = cmp.mapping(function(fallback)
                  if copilot_suggestion.is_visible() then
                      copilot_suggestion.accept()
                  elseif cmp.visible() then 
                      cmp.select_next_item()
                  elseif luasnip.expand_or_jumpable() then 
                      luasnip.expand_or_jump()
                  else
                      fallback()
                  end
              end, { 'i', 's' }),
              
              ['<S-Tab>'] = cmp.mapping(function(fallback)
                  if cmp.visible() then cmp.select_prev_item()
                  elseif luasnip.expand_or_jumpable() then luasnip.jump(-1)
                  else fallback()
                  end
              end, { 'i', 's' }),
          }),
          
          sources = cmp.config.sources({
              { name = 'nvim_lsp' },
              { name = 'nvim_lsp_signature_help' },
              { name = 'treesitter' },
              { name = 'luasnip' },
              { name = 'conjure' },
              { name = 'path' },
          }, {
              { name = 'buffer' },
          })
      })
    '';
  };

  home.file.".clojure/deps.edn".text = ''
    {:aliases
     {:nrepl {:extra-deps {nrepl/nrepl {:mvn/version "1.8.0"}
                           cider/cider-nrepl {:mvn/version "0.64.1"}}
              :main-opts ["-m" "nrepl.cmdline"
                          "--middleware" "[cider.nrepl/cider-middleware]"
                          "--interactive"]}}}
  '';
}
