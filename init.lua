vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set by offline/install.sh on machines that can't reach GitHub: everything is
-- already on disk, so nothing should try to download or check for updates.
vim.g.offline = vim.uv.fs_stat(vim.fn.stdpath("data") .. "/offline") ~= nil

require("alex.set")
require("alex.keymaps")
require("config.lazy")
