-- ~/.config/nvim/init.lua

vim.g.mapleader = ","
vim.g.maplocalleader = ","

-- Options --------------------------------------------------------------------
local o = vim.opt
o.number = true
o.relativenumber = true
o.showmode = false          -- lualine shows the mode
o.wrap = false
o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.cursorline = true
o.colorcolumn = "80"
o.scrolloff = 8
o.sidescrolloff = 15
o.swapfile = false
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.inccommand = "split"
o.mouse = "a"
o.termguicolors = true
o.signcolumn = "yes"
o.splitright = true
o.splitbelow = true
o.updatetime = 250

-- Keymaps --------------------------------------------------------------------
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>")
map({ "n", "i", "v", "o", "c" }, "§", "<Esc>")
map("n", "<leader>w", "<cmd>w<CR>")
map("n", "<leader>ev", "<cmd>edit $MYVIMRC<CR>")
map("n", "<leader>tc", "<cmd>tabclose<CR>")
map("t", "<C-o>", [[<C-\><C-n>]])
map("i", "<M-o>", "<Esc>o")
-- Pasting over a selection keeps the register
map("x", "p", "P")
-- System clipboard
map("v", "<leader>y", '"+y')
map({ "n", "v" }, "<leader>p", '"+p')
map({ "n", "v" }, "<leader>P", '"+P')
-- Quickfix
map("n", "<leader>ro", "<cmd>copen<CR>")
map("n", "<leader>rh", "<cmd>cclose<CR>")
map("n", "<leader>rc", function() vim.fn.setqflist({}) vim.cmd.cclose() end)

-- Autocommands ---------------------------------------------------------------
local aug = vim.api.nvim_create_augroup("user", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Only highlight the cursor line / colour column in the active window
autocmd("WinEnter", { group = aug, callback = function()
  vim.wo.cursorline = true
  vim.wo.colorcolumn = "80"
end })
autocmd("WinLeave", { group = aug, callback = function()
  vim.wo.cursorline = false
  vim.wo.colorcolumn = ""
end })

-- Reload files changed outside Neovim
autocmd({ "FocusGained", "BufEnter", "WinEnter" }, { group = aug, command = "silent! checktime" })

-- Strip trailing whitespace and blank lines at EOF on save
autocmd("BufWritePre", { group = aug, callback = function()
  if not vim.bo.modifiable or vim.bo.binary or vim.bo.filetype == "diff" then return end
  local view = vim.fn.winsaveview()
  vim.cmd([[keeppatterns silent! %s/\s\+$//e]])
  vim.cmd([[keeppatterns silent! %s/\n\+\%$//e]])
  vim.fn.winrestview(view)
end })

autocmd("TextYankPost", { group = aug, callback = function() vim.hl.on_yank() end })

-- Plugins (lazy.nvim) ---------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Theme & UI
  {
    "navarasu/onedark.nvim",
    priority = 1000,
    config = function()
      require("onedark").setup({ style = "dark" })
      require("onedark").load()
    end,
  },
  { "nvim-tree/nvim-web-devicons", lazy = true },
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = { theme = "onedark" },
      sections = {
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { { "filename", path = 1 } },
      },
    },
  },

  -- Files & search
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<C-e>", "<cmd>NvimTreeToggle<CR>", desc = "File tree" },
      { "<leader>e", "<cmd>NvimTreeFindFile<CR>", desc = "Reveal file in tree" },
    },
    opts = { actions = { open_file = { quit_on_open = true } } },
  },
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<C-p>", "<cmd>FzfLua files<CR>", desc = "Files" },
      { "<C-b>", "<cmd>FzfLua oldfiles cwd_only=true<CR>", desc = "Recent files" },
      { "<C-t>", "<cmd>FzfLua lsp_document_symbols<CR>", desc = "Symbols" },
      { "<leader>/", "<cmd>FzfLua live_grep<CR>", desc = "Grep" },
      { "<leader>b", "<cmd>FzfLua buffers<CR>", desc = "Buffers" },
    },
    opts = { winopts = { height = 0.4, width = 1, row = 1 } },
  },

  -- LSP, completion, formatting
  { "mason-org/mason.nvim", opts = {} },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = { ensure_installed = { "lua_ls", "ts_ls", "ruby_lsp" } },
  },
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = { preset = "super-tab" },
      completion = { documentation = { auto_show = true } },
    },
  },
  {
    "stevearc/conform.nvim",
    keys = {
      { "<leader>f", function() require("conform").format({ lsp_format = "fallback" }) end, desc = "Format" },
    },
    opts = {
      formatters_by_ft = {
        ruby = { "rubocop" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        javascriptreact = { "prettier" },
        typescriptreact = { "prettier" },
        eruby = { "htmlbeautifier", stop_after_first = true },
      },
    },
  },

  -- Syntax
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "bash", "css", "dockerfile", "embedded_template", "go", "html", "javascript",
        "json", "lua", "markdown", "markdown_inline", "python", "ruby", "scss", "sql",
        "terraform", "tsx", "typescript", "vim", "vimdoc", "yaml",
      })
      autocmd("FileType", { group = aug, callback = function(args)
        if pcall(vim.treesitter.start, args.buf) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end })
    end,
  },

  -- Git
  "tpope/vim-fugitive",
  "tpope/vim-rhubarb",
  { "lewis6991/gitsigns.nvim", opts = {} },

  -- Editing
  "tpope/vim-surround",
  "tpope/vim-repeat",
  "tpope/vim-unimpaired",
  "tpope/vim-eunuch",
  "tpope/vim-endwise",
  "wellle/targets.vim",
  "AndrewRadev/splitjoin.vim",
  {
    "junegunn/vim-easy-align",
    keys = { { "ga", "<Plug>(EasyAlign)", mode = { "n", "x" } } },
  },

  -- Ruby / Rails
  "tpope/vim-rails",
  "tpope/vim-bundler",

  -- Tests
  {
    "vim-test/vim-test",
    keys = {
      { "<leader>rt", "<cmd>TestNearest<CR>" },
      { "<leader>rs", "<cmd>TestFile<CR>" },
      { "<leader>ra", "<cmd>TestSuite<CR>" },
      { "<leader>rl", "<cmd>TestLast<CR>" },
      { "<leader>rv", "<cmd>TestVisit<CR>" },
      { "<leader>tt", "<cmd>TestNearest<CR>" },
      { "<leader>ts", "<cmd>TestFile<CR>" },
      { "<leader>ta", "<cmd>TestSuite<CR>" },
      { "<leader>tl", "<cmd>TestLast<CR>" },
    },
    init = function()
      vim.g["test#strategy"] = "neovim_sticky"
      vim.g["test#neovim#term_position"] = "vert botright"
      -- Run tests inside docker compose when the project has a compose file
      if vim.fn.filereadable("docker-compose.yml") == 1 or vim.fn.filereadable("compose.yaml") == 1 then
        vim.cmd([[
          function! DockerTransform(cmd) abort
            return 'docker compose run --rm app ' . a:cmd
          endfunction
        ]])
        vim.g["test#custom_transformations"] = { docker = vim.fn["DockerTransform"] }
        vim.g["test#transformation"] = "docker"
      end
    end,
  },

  -- Tmux: Ctrl-h/j/k/l across Vim splits and tmux panes
  "christoomey/vim-tmux-navigator",

  -- Time tracking
  "wakatime/vim-wakatime",
}, {
  install = { colorscheme = { "onedark" } },
  change_detection = { notify = false },
})

-- LSP --------------------------------------------------------------------------
vim.lsp.config("lua_ls", {
  settings = { Lua = { diagnostics = { globals = { "vim" } } } },
})

autocmd("LspAttach", { group = aug, callback = function(args)
  local opts = { buffer = args.buf }
  map("n", "gd", vim.lsp.buf.definition, opts)
  map("n", "gy", vim.lsp.buf.type_definition, opts)
  map("n", "gi", vim.lsp.buf.implementation, opts)
  map("n", "gr", vim.lsp.buf.references, opts)
  map("n", "<leader>rn", vim.lsp.buf.rename, opts)
  map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
end })

vim.diagnostic.config({ virtual_text = true, severity_sort = true })
