-- Languages to enable tree-sitter for
local languages = { "lua", "vim", "vimdoc", "typescript", "javascript", "python", "rust", "go", "bash" }

-- Update parsers if needed (silently checks and only updates outdated parsers)
require("nvim-treesitter").update(languages)

-- Enable tree-sitter highlighting and indentation for specified languages
vim.api.nvim_create_autocmd("FileType", {
	pattern = languages,
	callback = function()
		vim.treesitter.start()
		-- Rust keeps the built-in GetRustIndent(), which matches rustfmt better.
		if vim.bo.filetype ~= "rust" then
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
		vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
		vim.wo[0][0].foldmethod = "expr"
	end,
})

-- Command to install configured languages
vim.api.nvim_create_user_command("TSInstallConfigured", function()
	require("nvim-treesitter").install(languages)
end, {})
