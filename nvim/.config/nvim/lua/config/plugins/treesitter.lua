return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		-- .razor/.cshtml must get the razor filetype, or the HTML parser
		-- takes over and @code blocks go unhighlighted
		vim.filetype.add({
			extension = {
				razor = "razor",
				cshtml = "razor",
			},
		})

		require("nvim-treesitter").install({
			-- .NET
			"c_sharp",
			"razor",
			"html",
			"css",
			"javascript",
			"json",
			"xml",
			-- everything else
			"c",
			"cpp",
			"rust",
			"zig",
			"typescript",
			"lua",
			"vim",
			"vimdoc",
			"query",
			"markdown",
			"markdown_inline",
		})

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-features", { clear = true }),
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
				if not lang or not vim.treesitter.language.add(lang) then
					return -- no parser installed for this filetype
				end

				vim.treesitter.start(args.buf, lang)

				-- only enable folds/indent where the language ships those queries
				if vim.treesitter.query.get(lang, "folds") then
					vim.wo.foldmethod = "expr"
					vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
					vim.wo.foldlevel = 99
				end
				if vim.treesitter.query.get(lang, "indents") then
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
