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

-- ---------- Plugin (lazy.nvim) e language server gl-ls ----------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git", "clone", "--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	{
		"hrsh7th/nvim-cmp",
		dependencies = { "hrsh7th/cmp-nvim-lsp" },
		config = function()
			local cmp = require("cmp")
			cmp.setup({
				sources = { { name = "nvim_lsp" } },
				completion = { keyword_length = 0 },
				mapping = cmp.mapping.preset.insert({
					["<CR>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.confirm({ select = true })
						else
							fallback()
							cmp.complete()
						end
					end, { "i", "s" }),
					["<Tab>"] = cmp.mapping.select_next_item(),
					["<S-Tab>"] = cmp.mapping.select_prev_item(),
				}),
			})
		end,
	},
})

require("glls")

local function glls_colors()
	vim.api.nvim_set_hl(0, "@lsp.type.struct.yaml", { fg = "#f38ba8" })     -- axes/stack/base
	vim.api.nvim_set_hl(0, "@lsp.type.namespace.yaml", { fg = "#cba6f7" })  -- streams
	vim.api.nvim_set_hl(0, "@lsp.type.class.yaml", { fg = "#a6e3a1" })      -- nomi degli stream
	vim.api.nvim_set_hl(0, "@lsp.type.decorator.yaml", { fg = "#800020" })  -- spread
end
glls_colors()
vim.api.nvim_create_autocmd("ColorScheme", { callback = glls_colors })

vim.lsp.inlay_hint.enable(true)
vim.keymap.set("n", "K", vim.lsp.buf.hover)
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action)

vim.o.updatetime = 500
vim.api.nvim_create_autocmd("CursorHold", {
	callback = function()
		vim.lsp.buf.hover()
	end,
})
