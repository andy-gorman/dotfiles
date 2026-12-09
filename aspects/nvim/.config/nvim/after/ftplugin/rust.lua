-- The built-in Rust ftplugin sets shiftwidth/softtabstop to 4 but leaves the
-- global tabstop of 2, so any literal tab would render misaligned.
vim.bo.tabstop = 4
