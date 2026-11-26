local is_windows = require("utils.platform").is_windows
local can_build_jsregexp = not is_windows
    and vim.fn.executable("make") == 1
    and (vim.fn.executable("gcc") == 1 or vim.fn.executable("cc") == 1 or vim.fn.executable("clang") == 1)

return {
  {
    "hrsh7th/cmp-nvim-lsp",
  },
  {
    "L3MON4D3/LuaSnip",
    event = "InsertEnter",
    build = can_build_jsregexp and "make install_jsregexp" or false,
    dependencies = {
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load()
    end,
  },
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "windwp/nvim-autopairs",
    },
    config = function()
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'
      local tab_confirming_completion = false
      local tab_confirm_token = 0

      local function can_jump(direction)
        if luasnip.locally_jumpable then
          return luasnip.locally_jumpable(direction)
        end

        return luasnip.jumpable(direction)
      end

      local function completion_already_inserts_pair(item)
        if item.data and type(item.data) == 'table' and item.data.funcParensDisabled then
          return true
        end

        local insert_text = item.insertText
        local text_edit = item.textEdit and item.textEdit.newText

        return (insert_text and insert_text:match('[%(%[%$]'))
            or (text_edit and text_edit:match('[%(%[%$]'))
      end

      local function add_call_parentheses(char, item, bufnr)
        if char == '' or completion_already_inserts_pair(item) then
          return
        end

        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local line = vim.api.nvim_get_current_line()
        local char_before = line:sub(col, col)
        local char_after = line:sub(col + 1, col + 1)

        if char_before == char or char_after == char then
          return
        end

        vim.api.nvim_buf_set_text(bufnr, row - 1, col, row - 1, col, { '()' })
        vim.api.nvim_win_set_cursor(0, { row, col + 1 })
      end

      local cmp_confirm_done

      vim.schedule(function()
        local ok, cmp_autopairs = pcall(require, 'nvim-autopairs.completion.cmp')
        if not ok then
          return
        end

        local cmp_autopairs_filetypes = vim.deepcopy(cmp_autopairs.filetypes)
        if not cmp_autopairs_filetypes or not cmp_autopairs_filetypes['*'] then
          return
        end

        if cmp_autopairs_filetypes['*']['('] then
          cmp_autopairs_filetypes['*']['('].handler = add_call_parentheses
        end
        if cmp_autopairs_filetypes.python and cmp_autopairs_filetypes.python['('] then
          cmp_autopairs_filetypes.python['('].handler = add_call_parentheses
        end

        cmp_confirm_done = cmp_autopairs.on_confirm_done({
          filetypes = cmp_autopairs_filetypes,
        })
      end)

      local function confirm_completion_with_tab()
        tab_confirm_token = tab_confirm_token + 1
        local token = tab_confirm_token

        tab_confirming_completion = true
        local confirmed = cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })

        if confirmed then
          vim.defer_fn(function()
            if tab_confirm_token == token then
              tab_confirming_completion = false
            end
          end, 1000)
        else
          tab_confirming_completion = false
        end

        return confirmed
      end

      cmp.event:on('confirm_done', function(event)
        if tab_confirming_completion then
          tab_confirm_token = tab_confirm_token + 1
          tab_confirming_completion = false
          if cmp_confirm_done then
            cmp_confirm_done(event)
          end
        end
      end)

      cmp.setup({
        preselect = cmp.PreselectMode.None,
        completion = {
          completeopt = "menu,menuone,noinsert,noselect",
        },
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)  -- LuaSnip만 사용
          end,
        },
        window = {
          completion = cmp.config.window.bordered(),
          documentation = cmp.config.window.bordered(),
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.abort()
            end
            fallback()
          end, { 'i', 's' }),
          ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              if not cmp.get_selected_entry() then
                cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
              end

              if not confirm_completion_with_tab() then
                fallback()
              end
            elseif can_jump(1) then
              luasnip.jump(1)
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
            elseif can_jump(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { 'i', 's' }),
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },      -- LSP 자동완성
          { name = 'luasnip' },       -- 스니펫
        }, {
          { name = 'buffer' },        -- 버퍼에서 단어
          { name = 'path' },          -- 파일 경로
        })
      })

      cmp.setup.cmdline(':', {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({
          { name = 'cmdline' },
        }, {
          { name = 'path' },
        }),
      })

      cmp.setup.cmdline('/', {
        mapping = cmp.mapping.preset.cmdline(),
        sources = {
          { name = 'buffer' },
        },
      })

    end,
  },
}
