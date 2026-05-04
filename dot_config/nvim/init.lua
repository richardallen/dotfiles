-- =============================================================================
-- Neovim config — minimal, focused on syntax highlighting & good defaults
-- Plugin manager: lazy.nvim (auto-bootstrapped)
-- =============================================================================

-- -- Options ------------------------------------------------------------------
local opt = vim.opt

opt.number         = true          -- Line numbers
opt.relativenumber = true          -- Relative line numbers (easier motion)
opt.signcolumn     = "yes"         -- Always show sign column (no layout shift)
opt.cursorline     = true          -- Highlight current line

opt.tabstop        = 2             -- Visual width of a tab
opt.shiftwidth     = 2             -- Indent width
opt.expandtab      = true          -- Spaces, not tabs
opt.smartindent    = true

opt.wrap           = false         -- No line wrapping
opt.scrolloff      = 8             -- Keep 8 lines visible above/below cursor
opt.sidescrolloff  = 8

opt.ignorecase     = true          -- Case-insensitive search…
opt.smartcase      = true          -- …unless you type a capital
opt.hlsearch       = true          -- Highlight search matches
opt.incsearch      = true          -- Live search as you type

opt.termguicolors  = true          -- True-color support (required for most themes)
opt.splitright     = true          -- Vertical splits open to the right
opt.splitbelow     = true          -- Horizontal splits open below

opt.updatetime     = 250           -- Faster CursorHold events
opt.timeoutlen     = 300           -- Faster key sequence timeout

opt.undofile       = true          -- Persistent undo across sessions
opt.swapfile       = false
opt.backup         = false

opt.clipboard      = "unnamedplus" -- Sync with system clipboard

vim.g.mapleader      = " "         -- Space as leader key
vim.g.maplocalleader = " "

-- -- Keymaps -------------------------------------------------------------------
local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

-- Clear search highlights
map("n", "<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlights")

-- Better window navigation
map("n", "<C-h>", "<C-w>h", "Move to left window")
map("n", "<C-j>", "<C-w>j", "Move to lower window")
map("n", "<C-k>", "<C-w>k", "Move to upper window")
map("n", "<C-l>", "<C-w>l", "Move to right window")

-- Stay in visual mode when indenting
map("v", "<", "<gv", "Indent left")
map("v", ">", ">gv", "Indent right")

-- Move lines up/down in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", "Move selection down")
map("v", "K", ":m '<-2<CR>gv=gv", "Move selection up")

-- -- Bootstrap lazy.nvim -------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- -- Plugins ------------------------------------------------------------------
require("lazy").setup({

    -- Colorscheme: Catppuccin (matches your Zed theme)
    {
        "catppuccin/nvim",
        name    = "catppuccin",
        priority = 1000,           -- Load before other plugins
        opts    = {
            flavour          = "mocha",
            transparent_background = false,
            integrations     = {
                treesitter = true,
            },
        },
        config  = function(_, opts)
            require("catppuccin").setup(opts)
            vim.cmd.colorscheme("catppuccin")
        end,
    },

    -- Tree-sitter: accurate syntax highlighting for 100+ languages
    {
        "nvim-treesitter/nvim-treesitter",
        lazy  = false,   -- plugin explicitly does not support lazy-loading
        build = ":TSUpdate",
        config = function()
            -- Enable treesitter highlighting for every filetype that has a parser
            vim.api.nvim_create_autocmd("FileType", {
                pattern  = "*",
                callback = function() pcall(vim.treesitter.start) end,
            })
            -- Install parsers for primary languages (no-op if already installed)
            require("nvim-treesitter").install({
                "lua", "vim", "vimdoc",
                "typescript", "tsx", "javascript",
                "python", "go", "rust",
                "json", "toml", "yaml",
                "markdown", "markdown_inline",
                "bash", "html", "css", "sql", "dockerfile",
            })
        end,
    },

}, {
    -- lazy.nvim UI options
    ui = { border = "rounded" },
    checker = { enabled = false },  -- Don't auto-check for plugin updates
})
