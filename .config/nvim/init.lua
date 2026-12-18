-- ported from the previous vimrc

-- plugins are managed by lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { "neovim/nvim-lspconfig" },
  { "mason-org/mason.nvim", opts = { PATH = "append" } },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = { "expert", "basedpyright", "ruff", "lua-language-server" }
    },
  },
  {
    "ibhagwan/fzf-lua",
    opts = {},
    keys = {
      { "<leader>ff", function() require("fzf-lua").files() end,                 desc = "Find files" },
      { "<leader>fg", function() require("fzf-lua").live_grep() end,             desc = "Grep" },
      { "<leader>fb", function() require("fzf-lua").buffers() end,               desc = "Buffers" },
      { "<leader>fr", function() require("fzf-lua").lsp_references() end,        desc = "References" },
      { "<leader>fs", function() require("fzf-lua").lsp_document_symbols() end,  desc = "Symbols" },
      { "<leader>fd", function() require("fzf-lua").diagnostics_document() end,  desc = "Diagnostics" },
    },
  },
}, {
  -- not in dotfiles so new versions don't become annoying
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
  change_detection = { notify = false },
})

vim.opt.ignorecase = true
vim.opt.number = true
vim.opt.mouse = "a"

vim.opt.undofile = true
vim.opt.backup = true
vim.opt.backupdir:remove(".")
vim.fn.mkdir(vim.fn.stdpath("state") .. "/backup", "p")

vim.opt.termguicolors = false
vim.opt.background = "dark"
vim.cmd.colorscheme("desert")
vim.cmd([[
  hi WinSeparator ctermfg=238 ctermbg=235
  hi LineNr       ctermfg=yellow
  hi StatusLine   ctermfg=235 ctermbg=245
  hi StatusLineNC ctermfg=235 ctermbg=237
  hi Search       ctermbg=58  ctermfg=15
  hi clear SignColumn
  hi SignColumn   ctermbg=235
  hi EndOfBuffer  ctermfg=237 ctermbg=235
]])

vim.opt.fillchars = { vert = " ", stl = " ", stlnc = " " }
vim.opt.statusline = "%t[%{strlen(&fenc)?&fenc:'none'},%{&ff}]%h%m%r%y"
  .. "%{empty($VIRTUAL_ENV)?'':'('.fnamemodify($VIRTUAL_ENV,':t').')'}"
  .. "%=%c,%l/%L %P"

-- match iTerm2's Natural Text Editing.
-- no "set <M-b>=" workarounds needed for neovim, yay
local map = vim.keymap.set
map("i", "<M-b>", "<S-Left>")   -- alt+left: word back
map("i", "<M-f>", "<S-Right>")  -- alt+right: word forward
map("i", "<M-d>", "<C-o>dw")    -- alt+del: delete next word
map("i", "<M-BS>", "<C-w>")     -- alt+backspace: delete previous word
map("i", "<C-a>", "<Home>")     -- cmd+left: start of line
map("i", "<C-e>", function()    -- cmd+right: end of line (or close completion popup)
  return vim.fn.pumvisible() == 1 and "<C-e>" or "<End>"
end, { expr = true })
map("i", "<C-d>", "<Del>")      -- del: delete next char
-- cmd+backspace sends ^U, which already deletes back to start of line

-- LANGUAGE SERVERS
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
    },
  },
})

-- so they start automatically
vim.lsp.enable({ "expert", "elp", "basedpyright", "ruff", "lua_ls" })

vim.diagnostic.config({ virtual_text = true })  -- show errors next to the code
vim.opt.completeopt = { "menuone", "noselect", "popup" }

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then return end

    -- complete as you type
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end

    -- format on save
    -- vim.api.nvim_create_autocmd("BufWritePre", {
    --   buffer = args.buf,
    --   callback = function() vim.lsp.buf.format({ bufnr = args.buf, id = client.id }) end,
    -- })

    -- delegate on basedpyright for hover docs
    -- ruff will just lint and format
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
  end,
})

-- Format the current file with its language server: \=
vim.keymap.set("n", "<leader>=", vim.lsp.buf.format, { desc = "Format file" })

-- macOS crontab -e needs the file written in place, not replaced
vim.api.nvim_create_autocmd("FileType", {
  pattern = "crontab",
  callback = function() vim.opt_local.backupcopy = "yes" end,
})