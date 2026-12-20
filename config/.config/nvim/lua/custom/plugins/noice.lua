---@diagnostic disable: undefined-global
return {
  'folke/noice.nvim',
  event = 'VeryLazy',
  dependencies = {
    'MunifTanjim/nui.nvim',
    'rcarriga/nvim-notify',
  },

  opts = {
    lsp = {
      override = {
        ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
        ['vim.lsp.util.stylize_markdown'] = true,
        ['cmp.entry.get_documentation'] = true,
      },
    },

    notify = {
      enabled = true,
      view = 'notify',
    },

    presets = {
      bottom_search = true,
      command_palette = true,
      long_message_to_split = true,
      inc_rename = false,
      lsp_doc_border = false,
    },
  },

  config = function(_, opts)
    local function set_notify_bg()
      local normal = vim.api.nvim_get_hl(0, { name = 'Normal', link = false })
      local bg = normal.bg
      if not bg then
        local cs = vim.g.colors_name or ''
        bg = cs:find 'catppuccin' and '#1e1e2e' or '#0e1018'
      end
      vim.api.nvim_set_hl(0, 'NotifyBackground', { bg = bg })
    end

    set_notify_bg()
    vim.api.nvim_create_autocmd('ColorScheme', {
      group = vim.api.nvim_create_augroup('notify-bg-sync', { clear = true }),
      callback = set_notify_bg,
    })

    require('noice').setup(opts)

    local keymap = vim.keymap.set

    keymap('n', '<leader>nh', '<cmd>Noice history<CR>', { desc = 'Noice History' })
    keymap('n', '<leader>nn', '<cmd>Noice<CR>', { desc = 'Noice Notifications' })
    keymap('n', '<leader>nd', '<cmd>Noice dismiss<CR>', { desc = 'Noice Dismiss' })
    keymap('n', '<leader>nl', '<cmd>Noice last<CR>', { desc = 'Noice Last Message' })
  end,
}
