-- Focus mode: hide everything the LSP shows without being asked, so writing
-- code is free of distractions. Neovim starts in focus mode; <leader>A toggles it.
-- Things you ask for (gd, K, rename, <C-space> completion, <C-k> signature)
-- keep working either way.
vim.g.focus_mode = true

local diagnostics_shown = {
	virtual_text = true,
	underline = true,
	signs = vim.g.have_nerd_font and {
		text = {
			[vim.diagnostic.severity.ERROR] = "󰅚 ",
			[vim.diagnostic.severity.WARN] = "󰀪 ",
			[vim.diagnostic.severity.INFO] = "󰋽 ",
			[vim.diagnostic.severity.HINT] = "󰌶 ",
		},
	} or {},
}

-- Only red/yellow squiggles (errors and warnings) and the lualine counts;
-- <leader>vd shows the message under the cursor
local diagnostics_hidden = {
	virtual_text = false,
	underline = { severity = { min = vim.diagnostic.severity.WARN } },
	signs = false,
}

-- Inlay hints have their own toggle (<leader>hl); remember whether they were
-- on so leaving focus mode puts them back
local inlay_hints_were_on = false

local function apply()
	local focus = vim.g.focus_mode

	vim.diagnostic.config(focus and diagnostics_hidden or diagnostics_shown)

	if focus then
		inlay_hints_were_on = vim.lsp.inlay_hint.is_enabled()
		vim.lsp.inlay_hint.enable(false)
	else
		vim.lsp.inlay_hint.enable(inlay_hints_were_on)
	end

	-- The completion menu checks vim.g.focus_mode itself (see blink.lua), but the
	-- signature trigger only takes a boolean. blink reads this table on every
	-- keystroke, so changing it takes effect immediately.
	local ok_blink, blink_config = pcall(require, "blink.cmp.config")
	if ok_blink and blink_config.signature then
		blink_config.signature.trigger.enabled = not focus
	end

	local ok_lualine, lualine = pcall(require, "lualine")
	if ok_lualine then
		lualine.refresh()
	end
end

apply()

vim.keymap.set("n", "<leader>A", function()
	vim.g.focus_mode = not vim.g.focus_mode
	apply()
	vim.notify(vim.g.focus_mode and "Focus mode on" or "Focus mode off")
end, { desc = "Toggle focus mode" })
