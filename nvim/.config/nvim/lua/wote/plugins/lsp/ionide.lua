return {
	"ionide/Ionide-vim",
	ft = "fsharp",
	dependencies = {
		"neovim/nvim-lspconfig",
	},
	event = "VeryLazy",
	init = function()
		vim.g["fsharp#fsautocomplete_command"] = { vim.fn.expand("~/.nix-profile/bin/ranvierautocomplete") }
		vim.g["fsharp#automatic_workspace_init"] = 1
	end,
}
