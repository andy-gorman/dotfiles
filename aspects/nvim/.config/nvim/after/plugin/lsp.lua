-- Global mappings
vim.keymap.set("n", "<Leader>e", vim.diagnostic.open_float)
vim.keymap.set("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end)
vim.keymap.set("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end)

vim.keymap.set("n", "<Leader>q", vim.diagnostic.setloclist)

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition)
		vim.keymap.set("n", "K", vim.lsp.buf.hover)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation)
		vim.keymap.set("n", "gr", vim.lsp.buf.references)
		vim.keymap.set("n", "<Leader>ca", vim.lsp.buf.code_action)
		vim.keymap.set("n", "<Leader>cr", vim.lsp.buf.rename)

		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client.name == "oxfmt" then
			vim.api.nvim_create_autocmd("BufWritePre", {
				buffer = args.buf,
				callback = function()
					vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
				end,
			})
		elseif client and client.name == "oxlint" then
			vim.api.nvim_create_autocmd("BufWritePre", {
				buffer = args.buf,
				callback = function()
					vim.lsp.buf.code_action({
						bufnr = args.buf,
						context = { only = { "source.fixAll.oxc" }, diagnostics = {} },
						apply = true,
					})
				end,
			})
		end
	end,
})

-- lspconfig only enables typeAware when .oxlintrc.json mentions "typescript";
-- oxlint.config.ts projects never match, so force it to mirror the CLI flags.
vim.lsp.config("oxlint", {
	settings = {
		typeAware = true,
		unusedDisableDirectives = "deny",
	},
})

vim.lsp.enable({
	"tsc",
	"gopls",
	"lua_ls",
	"oxfmt",
	"oxlint",
	"rust_analyzer",
	"bash_ls",
})
