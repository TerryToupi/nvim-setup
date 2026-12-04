-- ~/.config/nvim/init.lua

-- Basic editor behaviour
vim.g.mapleader = " "
local o = vim.opt
o.number = true
o.mouse = "a"                 -- click, select, scroll with the mouse
o.clipboard = "unnamedplus"   -- use the system clipboard
o.termguicolors = true
o.expandtab = true            -- spaces, never tab characters
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.showtabline = 0             -- never show a tab bar
o.ignorecase = true
o.smartcase = true
o.undofile = true             -- undo history survives restarts
o.scrolloff = 5
o.signcolumn = "yes"

-- making <leader>w close current working buffer and place you on the active dir
vim.keymap.set('n', '<leader>w', ':e %:p:h | bd #<CR>', { silent = true, desc = 'Close buffer and open parent dir' })

-- Plugin manager (installs itself on first launch)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Monokai theme
  { "loctvl842/monokai-pro.nvim", priority = 1000,
    config = function() vim.cmd.colorscheme("monokai-pro") end },

  -- Syntax highlighting
  { "nvim-treesitter/nvim-treesitter", branch = "main", lazy = false, build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        -- main languages
        "bash", "c", "cpp", "rust", "odin", "zig",
        "asm", "nasm",                         -- GAS/generic asm and NASM
        -- other systems languages
        "go", "lua", "llvm",                   -- llvm = LLVM IR (.ll)
        -- build files and configs
        "make", "cmake", "meson", "ninja", "linkerscript", "toml",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function() pcall(vim.treesitter.start) end,
      })
    end },

  -- Ctrl+P fuzzy finder and command palette
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },

  -- Ctrl+D multi-cursor
  { "mg979/vim-visual-multi", init = function()
      vim.g.VM_maps = { ["Find Under"] = "<C-d>", ["Find Subword Under"] = "<C-d>" }
    end },

  -- Auto-close brackets and quotes
  { "windwp/nvim-autopairs", event = "InsertEnter", config = true },
})

-- Sublime-style keys
local map = vim.keymap.set
local ts = function(picker)
  return function() require("telescope.builtin")[picker]() end
end

map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>")   -- save
map("n", "<C-p>", ts("find_files"))                  -- Goto Anything
map("n", "<leader>p", ts("commands"))                -- command palette
map("n", "<leader>f", ts("live_grep"))               -- find in files (needs ripgrep)
map("n", "<leader>b", ts("buffers"))                 -- switch between open files

-- Ctrl+/ toggles comments (uses Neovim's built-in gc)
for _, key in ipairs({ "<C-/>", "<C-_>" }) do
  map("n", key, "gcc", { remap = true })
  map("v", key, "gc",  { remap = true })
end
