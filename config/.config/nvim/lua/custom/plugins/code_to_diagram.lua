---@diagnostic disable:undefined-global

--- NOTE: Helper function to fold diagram code blocks
local function fold_diagrams(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr, 'markdown')
  if not ok or not parser then
    return
  end
  local tree = parser:parse()[1]
  if not tree then
    return
  end

  local query = vim.treesitter.query.parse('markdown', '((fenced_code_block (info_string) @info (code_fence_content) @code))')

  --TODO: add mermaid and plantuml when needed
  local diagram_langs = { d2 = true }

  local cur_lang = nil
  for id, node in query:iter_captures(tree:root(), bufnr) do
    local name = query.captures[id]
    if name == 'info' then
      cur_lang = vim.treesitter.get_node_text(node, bufnr):match '^%s*(%S+)'
    elseif name == 'code' and diagram_langs[cur_lang] then
      local srow, _, _, _ = node:range()
      local parent = node:parent()
      local _, _, erow, _ = parent:range()
      --WARN: Start folding from srow + 1, never srow
      --NOTE: If srow is folded, image.nvim thinks the entire diagram s hidden
      if erow > srow then
        -- fold inner lines and closing backticks
        vim.api.nvim_buf_call(bufnr, function()
          pcall(vim.cmd, string.format('silent! %d, %dfold', srow + 1, erow))
        end)
      end
    end
  end
end

local SORA_D2_HEADER = [[
vars: {
  d2-config: {
    theme: 200
    theme-overrides: {
      N1: "#c8d0e0"
      N2: "#9aa4b8"
      N3: "#6a7890"
      N4: "#586478"
      N5: "#283448"
      N6: "#1e2430"
      N7: "#0e1018"
      B1: "#80c8e0"
      B2: "#80c8e0"
      B3: "#1e2430"
      B4: "#171a24"
      B5: "#14161e"
      B6: "#0a0c12"
      AA2: "#80c8e0"
      AA4: "#1e2430"
      AA5: "#14161e"
      AB4: "#283448"
      AB5: "#171a24"
    }
  }
}
]]

--- Prepend Sora overrides when active colorscheme is not Catppuccin
--- (D2 theme 200 Dark Mauve already matches Catppuccin Mocha).
--- Modifying source also gives separate diagram.nvim cache hashes per theme.
local function d2_source_for_theme(source)
  local cs = vim.g.colors_name or ''
  if cs:find 'catppuccin' then
    return source
  end
  return SORA_D2_HEADER .. '\n' .. source
end

return {
  -- 1. Luarocks for the 'magick' rock
  {
    'vhyrro/luarocks.nvim',
    priority = 1001,
    opts = {
      rocks = { 'magick' },
    },
  },

  -- 2. Image renderer configured for Ghostty's Kitty graphics protocol
  {
    '3rd/image.nvim',
    ft = 'markdown',
    dependencies = { 'luarocks.nvim' },
    opts = {
      backend = 'kitty', -- for ghostty natively supports this
      processor = 'magick_rock',
      integrations = {
        markdown = {
          enabled = true,
          clear_in_insert_mode = false,
          download_remote_images = true,
          only_render_image_at_cursor = false,
          filetypes = { 'markdown' },
        },
      },
      max_height_window_percentage = 75,
      max_width_window_percentage = 100,
      window_overlap_clear_enabled = true,
      window_overlap_clear_ft_ignore = {
        'cmp_menu',
        'cmp_docs',
        'noice',
      },
      editor_only_render_when_focused = false,
    },
    config = function(_, opts)
      require('image').setup(opts)
      -- center diagrams horizontally to match centered code blocks
      local ok, kitty = pcall(require, 'image/backends/kitty')
      if ok and kitty and kitty.render then
        local orig_render = kitty.render
        kitty.render = function(image, x, y, width, height)
          local win_info = vim.fn.getwininfo(image.window)[1]
          if win_info then
            local text_width = win_info.width - win_info.textoff
            if text_width > width then
              x = win_info.wincol - 1 + win_info.textoff + math.floor((text_width - width) / 2)
            end
          end
          return orig_render(image, x, y, width, height)
        end
      end
    end,
  },

  -- 3. Diagram plugin scoped to Mermaid
  {
    '3rd/diagram.nvim',
    dependencies = { '3rd/image.nvim' },
    ft = { 'markdown' },
    keys = {
      -- NOTE: keymap for rendering the diagram
      {
        '<leader>td',
        function()
          local diagram = require 'diagram'
          -- clear teh existing diagram
          diagram.clear()
          vim.schedule(function()
            diagram.render()
            vim.b.diagram_active = true
            fold_diagrams()
          end)
        end,
        ft = { 'markdown' },
        desc = '[T]oggle [D]iagram (Render & Fold Code)',
      },

      -- NOTE: Keymap for clearing the diagram
      {
        '<leader>tc',
        function()
          local diagram = require 'diagram'
          diagram.clear()
          vim.b.diagram_active = false
          -- Eliminate all folds and restore code
          vim.cmd 'silent! normal! zE'
        end,
        ft = { 'markdown' },
        desc = '[T]oggle Diagram [C]lear',
      },
    },
    opts = {

      events = {

        -- When will the diagram render
        render_buffer = {},
        -- When will the diagram clear
        clear_buffer = { 'BufLeave' },
      },

      renderer_options = {

        -- D2 config
        d2 = {
          -- theme options:
          -- 200:dark_mauve, 201:dark_flagship, 300:terminal_hacker
          theme_id = 200,
          -- layout enginine are dagre | elk | tala
          layout = 'elk',
          -- determines the scale of the diagram
          scale = 2,
          -- opt to make the diagram like excalidraw
          sketch = true,
        },
      },
    },
    config = function(_, opts)
      local diagram = require 'diagram'
      diagram.setup(opts)

      local d2_renderer = require 'diagram/renderers/d2'
      if d2_renderer and not d2_renderer._sora_wrapped then
        local orig_render = d2_renderer.render
        d2_renderer.render = function(source, options)
          return orig_render(d2_source_for_theme(source), options)
        end
        d2_renderer._sora_wrapped = true
      end

      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('diagram-theme-sync', { clear = true }),
        callback = function()
          vim.schedule(function()
            for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
              if vim.api.nvim_buf_is_valid(bufnr) and vim.b[bufnr].diagram_active and vim.fn.bufwinid(bufnr) ~= -1 then
                vim.api.nvim_buf_call(bufnr, function()
                  diagram.clear()
                  diagram.render()
                  fold_diagrams(bufnr)
                end)
              end
            end
          end)
        end,
      })
    end,
  },
}
