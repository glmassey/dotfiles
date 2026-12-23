-- Neovim settings for every machine
vim.opt.number = true       -- line numbers
vim.opt.expandtab = true    -- Tab puts in spaces
vim.opt.shiftwidth = 4      -- indent by 4
vim.opt.tabstop = 4         -- show a tab 4 wide
vim.opt.ignorecase = true   -- searches ignore case
vim.opt.smartcase = true    -- unless you type a capital
vim.opt.undofile = true     -- undo works after closing a file
-- Share the desktop's clipboard, except over ssh, where there is none
if not vim.env.SSH_TTY then vim.opt.clipboard = 'unnamedplus' end
