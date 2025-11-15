return {
	cmd = { "lua-language-server" },
	filetypes = { "lua" },
	root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
	settings = {
		Lua = {
			runtime = {
				version = "LuaJIT",
			},
			diagnostics = {
				globals = { "vim", "hs", },
				disable = { "missing-fields", }
			},
			workspace = {
				library = {
					vim.env.VIMRUNTIME,
					vim.fn.expand("~/.config/hammerspoon/Spoons/EmmyLua.spoon/annotations"),
				},
			},
			telemetry = {
				enable = false,
			},
		},
	},
}
