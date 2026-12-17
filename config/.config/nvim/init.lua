-- Abilita l'impostazione del titolo della finestra
vim.opt.title = true

-- Imposta il titolo usando il nome del file corrente (%t) e uno stato modificato (%m)
-- Puoi personalizzare il formato come preferisci
vim.opt.titlestring = "%t%( %m%)"

-- Carica le impostazioni comuni definite in ~/.vimrc
local vimrc = vim.fn.expand('~/.vimrc')
if vim.fn.filereadable(vimrc) == 1 then
    vim.cmd('source ' .. vimrc)
end

-- Undo persistente in una cartella solo di Neovim: il .vimrc la imposta a
-- ~/.vim/undo, ma il formato degli undo file di Neovim è incompatibile con
-- quello di Vim (E824) e i due editor si rovinerebbero la cronologia a vicenda.
local undodir = vim.fn.stdpath('state') .. '/undo'
vim.fn.mkdir(undodir, 'p')
vim.opt.undodir = undodir

-- Anteprima dal vivo di :s mentre lo scrivi, senza finestra separata
vim.opt.inccommand = "nosplit"

vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })
