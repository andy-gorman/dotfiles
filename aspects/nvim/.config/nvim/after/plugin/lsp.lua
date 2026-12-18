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
		local opts = { buffer = args.buf }
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
		vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
		vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
		vim.keymap.set("n", "<Leader>ca", vim.lsp.buf.code_action, opts)
		vim.keymap.set("n", "<Leader>cr", vim.lsp.buf.rename, opts)

		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
		end
		if client and (client.name == "oxfmt" or client.name == "rust_analyzer") then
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

-- Run clippy instead of plain `cargo check` for rust-analyzer's on-save diagnostics.
vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = { command = "clippy" },
		},
	},
})

vim.lsp.enable({
	"tsc",
	"gopls",
	"lua_ls",
	"oxfmt",
	"oxlint",
	"rust_analyzer",
	"bashls",
})
