-----------------------------------------------------------
-- Neovim Configuration (Kickstart + Lazy + Custom)
-----------------------------------------------------------

---@diagnostic disable: undefined-global

-- Bootstrap Lazy.nvim
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-- Toggle Inlay Hints Function
local toggle_inlay_hints = function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end

-- Toggle Virtual Text Function
local toggle_virtual_text = function()
  local current_value = vim.diagnostic.config().virtual_text
  if current_value then
    vim.diagnostic.config { virtual_text = false }
  else
    vim.diagnostic.config { virtual_text = true }
  end
end

-- Smart Buffer Close Function
local close_buffer = function()
  local buffers = vim.fn.getbufinfo { buflisted = 1 }

  if #buffers <= 1 then
    vim.cmd 'bd'
    vim.cmd 'Dashboard'
  else
    vim.cmd 'bd'
  end
end

-- Close All Buffers Function
local close_all_buffers = function()
  local buffers = vim.fn.getbufinfo { buflisted = 1 }
  for _, buf in ipairs(buffers) do
    vim.cmd('bd ' .. buf.bufnr)
  end
  vim.cmd 'Dashboard'
end

-----------------------------------------------------------
-- General Settings
-----------------------------------------------------------
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.clipboard = 'unnamedplus'
vim.opt.termguicolors = true
vim.opt.signcolumn = 'yes'
vim.opt.wrap = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.cursorline = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.scrolloff = 10
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'

-----------------------------------------------------------
-- Diagnostic
-----------------------------------------------------------
vim.diagnostic.config {
  virtual_text = false,
  virtual_lines = {
    current_line = true, -- only expand under current cursor line
    overflow = 'wrap', -- wrap long messages instead of truncating
    source = 'if_many',
  },
  update_in_insert = false,
  severity_sort = true, -- Changed 'severity' to 'severity_sort'
}

-----------------------------------------------------------
-- Keymaps
-----------------------------------------------------------
local map = vim.keymap.set
-- keymap to toggle vitrual text
vim.keymap.set('n', '<leader>tv', toggle_virtual_text, { desc = 'Toggle Diagnostic Virtual Text' })

-- KeyMap to toggle Inlay hints manually
map('n', '<leader>th', toggle_inlay_hints, { desc = 'Toggle Inlay Hints' })

-- KeyMap to close buffer
map('n', '<leader>bd', close_buffer, { desc = 'Close Buffer' })

-- KeyMap to close all buffers
map('n', '<leader>ba', close_all_buffers, { desc = 'Close All Buffers' })

-- Disable the default spacebar behavior in normal mode
map({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Clears search highlights by pressing Esc
map('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Search disgnostic list
map('n', '<leader>sd', vim.diagnostic.setloclist, { desc = 'Search Diagnostics list' })

-- Exit go into vim mode in terminal
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Navimation
map('n', '<C-h>', '<C-w><C-h>', { desc = 'Focus left window' })
map('n', '<C-l>', '<C-w><C-l>', { desc = 'Focus right window' })
map('n', '<C-j>', '<C-w><C-j>', { desc = 'Focus lower window' })
map('n', '<C-k>', '<C-w><C-k>', { desc = 'Focus upper window' })

-- Escape to normal mode
map('i', 'jk', '<Esc>', { desc = 'Exit Insert mode with jk' })

-- Toggle markdown render
map('n', '<leader>mr', function()
  require('render-markdown').toggle()
end, { desc = 'Toggle Markdown Render' })

-- whole buffer operation no more gg<some_key>G
-- something like y+aa or d+aa or v+aa or =aa
map({ 'o', 'x' }, 'aa', ':<C-u>normal! ggVG<CR>', { silent = true, desc = 'Yank entire buffer' })

-----------------------------------------------------------
-- Autocommands
-----------------------------------------------------------

-- Highlight text on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.hl_op()
  end,
  desc = 'Highlight text on yank',
})

-- Disable indent line for dashboard
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'dashboard',
  callback = function()
    vim.b.ibl_disable = true
    vim.opt_local.colorcolumn = ''
    vim.opt_local.cursorline = false
    vim.opt_local.relativenumber = false
  end,
})

-- Dim plain text in Markdown buffers using Markdown Normal
vim.api.nvim_create_autocmd({ 'FileType', 'BufWinEnter' }, {
  callback = function(args)
    if vim.bo[args.buf].buftype ~= '' then
      return
    end
    local win = vim.fn.bufwinid(args.buf)
    if win == -1 or vim.api.nvim_win_get_config(win).relative ~= '' then
      return
    end
    if vim.bo[args.buf].filetype == 'markdown' then
      vim.wo[win].winhighlight = 'Normal:MarkdownNormal'
    else
      vim.wo[win].winhighlight = ''
    end
  end,
})

-----------------------------------------------------------
-- Plugins (Lazy.nvim)
-----------------------------------------------------------
require('lazy').setup {

  -----------------------------------------------------------
  -- Core Plugins
  -----------------------------------------------------------
  { 'NMAC427/guess-indent.nvim', config = true },
  { 'folke/which-key.nvim', event = 'VeryLazy', config = true },

  -----------------------------------------------------------
  -- Telescope
  -----------------------------------------------------------
  {
    'nvim-telescope/telescope.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      'nvim-telescope/telescope-ui-select.nvim',
      'nvim-telescope/telescope-file-browser.nvim',
      'nvim-tree/nvim-web-devicons',
    },
    config = function()
      local telescope = require 'telescope'
      local fb_actions = telescope.extensions.file_browser.actions

      telescope.setup {
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
          file_browser = {
            hijack_netrw = true,
            use_ui_input = false,
            layout_strategy = 'horizontal',
            layout_config = {
              prompt_position = 'top',
            },
            -- for showing the .files
            hidden = true,
            sorting_strategy = 'ascending',
          },
        },
      }

      -- Load extensions
      pcall(telescope.load_extension, 'fzf')
      pcall(telescope.load_extension, 'ui-select')
      pcall(telescope.load_extension, 'file_browser')

      -- 🛰️ Keymaps
      local builtin = require 'telescope.builtin'
      local map = vim.keymap.set
      map('n', '<leader>sf', function()
        builtin.find_files {
          hidden = true,
          no_ignore = true,
          file_ignore_patterns = { '^.git/' },
        }
      end, { desc = 'Find files' })
      map('n', '<leader>sg', builtin.live_grep, { desc = 'Live grep' })
      map('n', '<leader>sb', builtin.buffers, { desc = 'Find buffers' })
      map('n', '<leader>sh', builtin.help_tags, { desc = 'Find help' })
      map('n', '<leader>sr', builtin.resume, { desc = 'Search Resume' })

      -- 🗂️ File Browser Keymaps
      map('n', '<leader>e', function()
        telescope.extensions.file_browser.file_browser {
          path = '%:p:h',
          select_buffer = true,
        }
      end, { desc = 'Open File Browser (current file dir)' })

      map('n', '<leader>E', function()
        telescope.extensions.file_browser.file_browser {
          path = vim.loop.cwd(),
        }
      end, { desc = 'Open File Browser (CWD)' })
    end,
  },

  -----------------------------------------------------------
  -- LSP + Mason (Modern API)
  -----------------------------------------------------------
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      { 'williamboman/mason.nvim', config = true },
      { 'williamboman/mason-lspconfig.nvim' },
      { 'WhoIsSethDaniel/mason-tool-installer.nvim' },
      {
        'j-hui/fidget.nvim',
        opts = {
          progress = {
            -- don't spam while typping
            suppress_on_insert = true,
            -- clear finished msg quicky
            display = { done_ttl = 1 },
            -- ignore = {}
          },
        },
      },
      'saghen/blink.cmp',
    },
    config = function()
      local servers = { 'lua_ls', 'bashls', 'pyright', 'texlab' }
      require('mason').setup()
      require('mason-tool-installer').setup { ensure_installed = servers }
      require('mason-lspconfig').setup {
        ensure_installed = servers,
        automatic_enable = {
          exclude = { 'rust_analyzer' },
        },
        handlers = {
          function(server_name)
            -- rustaceanvim handles rust_analyzer setup
            if server_name == 'rust_analyzer' then
              return
            end
            local capabilities = require('blink.cmp').get_lsp_capabilities()
            require('lspconfig')[server_name].setup {
              on_attach = function(_, bufnr)
                local map = function(keys, func, desc)
                  if desc then
                    desc = 'LSP: ' .. desc
                  end
                  vim.keymap.set('n', keys, func, { buffer = bufnr, desc = desc })
                end
                map('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
                map('gr', vim.lsp.buf.references, '[G]oto [R]eferences')
                map('K', vim.lsp.buf.hover, 'Hover Documentation')
                map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
                map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
              end,
              capabilities = capabilities,
              settings = {},
            }
          end,
        },
      }
    end,
  },

  -----------------------------------------------------------
  -- Formatter
  -----------------------------------------------------------
  {
    'stevearc/conform.nvim',
    event = 'BufWritePre',
    config = function()
      require('conform').setup {
        format_on_save = function(bufnr)
          local disable = { c = true, cpp = true }
          if disable[vim.bo[bufnr].filetype] then
            return
          end
          return { timeout_ms = 500, lsp_fallback = true }
        end,
        formatters_by_ft = {
          lua = { 'stylua' },
          dart = { 'dart_format' },
          rust = { 'rustfmt' },
          swift = { 'swiftformat' },
          json = { 'prettier' },
          markdown = { 'prettier' },
          sh = { 'shfmt' },
          zsh = { 'shfmt' },
        },
        formatters = {
          prettier = {
            prepend_args = {
              '--prose-wrap',
              'always',
              '--print-width',
              '80',
            },
          },
        },
      }
    end,
  },

  -----------------------------------------------------------
  -- Autocompletion
  -----------------------------------------------------------
  {
    'saghen/blink.cmp',
    event = { 'BufReadPre', 'BufNewFile' },
    version = '1.*',
    dependencies = {
      'rafamadriz/friendly-snippets',
      {
        'L3MON4D3/LuaSnip',
        version = 'v2.*',
        config = function()
          require('luasnip.loaders.from_lua').lazy_load { paths = { './snippets' } }
          require('luasnip.loaders.from_vscode').lazy_load()
        end,
      },
      'folke/lazydev.nvim',
    },
    opts = {
      keymap = {
        preset = 'default',

        ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
        ['<C-y>'] = false, -- disable ctrl+y
      },

      snippets = { preset = 'luasnip' },

      sources = { default = { 'lsp', 'path', 'snippets' } },
      appearance = { use_nvim_cmp_as_default = true, nerd_font_variant = 'normal' },
      fuzzy = { implementation = 'prefer_rust' },
    },
  },

  -----------------------------------------------------------
  -- COLOR SCHEME
  -----------------------------------------------------------
  -- {
  --   'ellisonleao/gruvbox.nvim',
  --   priority = 1000,
  --   config = function()
  --     require('gruvbox').setup {
  --       contrast = 'hard',
  --       transparent_mode = false,
  --     }
  --     vim.o.background = 'dark'
  --     vim.cmd.colorscheme 'gruvbox'
  --   end,
  -- },

  -- theme helper (reads shared theme state from ~/.config/theme/current)
  -- catppuccin (mocha) & sora dual-theme setup
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 1000,
    config = function()
      local function read_theme()
        local f = io.open(vim.fn.expand '~/.config/theme/current', 'r')
        if not f then
          return 'sora'
        end
        local name = (f:read '*l' or ''):gsub('%s+', '')
        f:close()
        return name == 'mocha' and 'mocha' or 'sora'
      end

      require('catppuccin').setup {
        flavour = 'auto', -- latte, frappe, macchiato, mocha
        background = { -- :h background
          light = 'latte',
          dark = 'mocha',
        },
        transparent_background = false, -- disables setting the background color.
        float = {
          transparent = false, -- enable transparent floating windows
          solid = false, -- use solid styling for floating windows, see |winborder|
        },
        term_colors = false, -- sets terminal colors (e.g. `g:terminal_color_0`)
        dim_inactive = {
          enabled = false, -- dims the background color of inactive window
          shade = 'dark',
          percentage = 0.15, -- percentage of the shade to apply to the inactive window
        },
        no_italic = false, -- Force no italic
        no_bold = false, -- Force no bold
        no_underline = false, -- Force no underline
        styles = { -- Handles the styles of general hi groups (see `:h highlight-args`):
          comments = { 'italic' }, -- Change the style of comments
          conditionals = { 'italic' },
          loops = {},
          functions = {},
          keywords = {},
          strings = {},
          variables = {},
          numbers = {},
          booleans = {},
          properties = {},
          types = {},
          operators = {},
          -- miscs = {}, -- Uncomment to turn off hard-coded styles
        },
        lsp_styles = { -- Handles the style of specific lsp hl groups (see `:h lsp-highlight`).
          virtual_text = {
            errors = { 'italic' },
            hints = { 'italic' },
            warnings = { 'italic' },
            information = { 'italic' },
            ok = { 'italic' },
          },
          underlines = {
            errors = { 'underline' },
            hints = { 'underline' },
            warnings = { 'underline' },
            information = { 'underline' },
            ok = { 'underline' },
          },
          inlay_hints = {
            background = true,
          },
        },
        color_overrides = {},
        custom_highlights = function(colors)
          return {

            -- custom highlight for markdown italics
            ['@markup.italic'] = { fg = colors.mauve, italic = true },
            -- legacy alias fallback
            ['@text.emphasis'] = { fg = colors.mauve, italic = true },
          }
        end,
        default_integrations = true,
        auto_integrations = false,
        integrations = {
          blink_cmp = true,
          gitsigns = true,
          nvimtree = true,
          notify = false,
          mini = {
            enabled = true,
            indentscope_color = '',
          },
          -- For more plugins integrations please scroll down (https://github.com/catppuccin/nvim#integrations)
        },
      }

      -- setup must be called before loading
      if read_theme() == 'mocha' then
        vim.cmd.colorscheme 'catppuccin-nvim'
      end
    end,
  },

  -- sora colorscheme
  {
    'Aejkatappaja/sora',
    name = 'sora',
    lazy = false,
    priority = 1000,
    config = function()
      local function read_theme()
        local f = io.open(vim.fn.expand '~/.config/theme/current', 'r')
        if not f then
          return 'sora'
        end
        local name = (f:read '*l' or ''):gsub('%s+', '')
        f:close()
        return name == 'mocha' and 'mocha' or 'sora'
      end

      require('sora').setup {
        transparent = false,
        italic = true,
        italic_comments = true,
        on_highlights = function(hl, colors)
          hl['MarkdownNormal'] = { fg = colors.fg_dim, bg = colors.bg }
          -- hl['@markup.strong'] = { fg = colors.gold, bold = true }
          -- hl['@markup.italic'] = { fg = colors.teal, italic = true }
          -- hl['@markup.raw'] = { fg = colors.cyan }
        end,
      }

      if read_theme() == 'sora' then
        vim.cmd.colorscheme 'sora'
      end
    end,
  },

  -----------------------------------------------------------
  -- TODO
  -----------------------------------------------------------
  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {},
  },

  -----------------------------------------------------------
  -- Imports
  -----------------------------------------------------------
  { import = 'kickstart.plugins' },
  { import = 'custom.plugins' },
}

-----------------------------------------------------------
-- HEHE
-----------------------------------------------------------
