require("utils.wsl-terminal").setup()

if vim.loader then
  vim.loader.enable()
end

local lazypath = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

local local_config = require("config.local")
local_config.load("user")
require("config.defaults").setup()

require("vim-options")
require("lazy").setup("plugins", {
  rocks = {
    enabled = false,
    hererocks = false,
  },
  performance = {
    cache = {
      enabled = true,
    },
    rtp = {
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})

vim.keymap.set("n", "<leader>lu", "<Cmd>Lazy update<CR>", { desc = "Lazy update plugins" })

vim.api.nvim_create_autocmd("User", {
  pattern = "LazyDone",
  callback = function()
    require("lazy").check()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "lazy",
  callback = function()
    vim.keymap.set("n", "<Esc>", "<Cmd>q<CR>", { buffer = true, nowait = true })
  end,
})
local_config.load("user.after")
require("lsp-init")
