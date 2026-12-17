return {
	-- Status
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		opts = {
			options = {
				theme = "catppuccin-nvim",
				component_separators = "|",
				section_separators = { left = "", right = "" },
				globalstatus = true,
			},
			sections = {
				lualine_a = {
					{ "mode", separator = { left = "" } },
				},
				lualine_b = { "branch", "diff", "diagnostics" },
				lualine_c = { "filename" },
				lualine_x = { "filetype" },
				lualine_y = { "progress" },
				lualine_z = {
					{
						function()
							local loc = require("lualine.components.location")()
							local sel = require("lualine.components.selectioncount")()
							if sel ~= "" then
								loc = loc .. " (" .. sel .. " sel)"
							end
							return loc
						end,
						separator = { right = "" },
					},
				},
			},
		},
	},

	-- Completely replaces the UI for messages, cmdline and the popupmenu
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			{ "MunifTanjim/nui.nvim", lazy = true },
			{ "rcarriga/nvim-notify", lazy = true, opts = { background_colour = "#000000" } },
		},
		opts = {
			lsp = {
				signature = { view = "signature" },
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
				},
			},
			presets = {
				bottom_search = true,
				command_palette = true,
				long_message_to_split = true,
				inc_rename = true,
				lsp_doc_border = true,
			},
			views = {
				mini = {
					win_options = { winblend = 0 },
				},
				signature = {
					view = "hover",
					size = {
						max_width = 80,
						max_height = 12,
					},
					border = {
						style = "rounded",
						padding = { 0, 2 },
					},
				},
			},
			routes = {
				{
					filter = {
						event = "notify",
						error = true,
						any = {
							-- Telescope
							{ find = "Nothing currently selected" },
							-- LSP
							{ find = "server cancelled the request" },
						},
					},
					opts = { skip = true },
				},
				{
					filter = {
						event = "msg_show",
						kind = { "echo", "echomsg" },
					},
					opts = { skip = true },
				},
				{
					filter = {
						event = "msg_show",
						kind = "",
						any = {
							-- Yank
							{ find = " lines yanked" },

							-- Move lines
							{ find = " lines moved" },
							{ find = " lines indented" },

							-- Bulk edit
							{ find = " fewer lines" },
							{ find = " more lines" },
							{ find = "1 more line" },
							{ find = "1 line less" },

							-- General messages
							{ find = "E21: Cannot make changes, 'modifiable' is off" },

							-- copilot.lua
							{ find = "code_name = ServerNotInitialized" },
							{ find = "code_name = InvalidParams" },
						},
					},
					opts = { skip = true },
				},
				{
					filter = {
						event = "msg_show",
						kind = "emsg",
						any = {
							{ find = "E37: No write since last change" },
						},
					},
					opts = { skip = true },
				},
				{
					filter = {
						event = "lsp",
						any = {
							{ find = "formatting" },
							{ find = "Diagnosing" },
							{ find = "Diagnostics" },
							{ find = "diagnostics" },
							{ find = "code_action" },
							{ find = "cargo check" },
							{ find = "Processing full semantic tokens" },
						},
					},
					opts = { skip = true },
				},
			},
		},
	},

	-- Improve the default `vim.ui` interfaces
	{
		"stevearc/dressing.nvim",
		lazy = true,
		init = function()
			vim.ui.select = function(...)
				require("lazy").load { plugins = { "dressing.nvim" } }
				return vim.ui.select(...)
			end
			vim.ui.input = function(...)
				require("lazy").load { plugins = { "dressing.nvim" } }
				return vim.ui.input(...)
			end
		end,
		opts = {
			input = {
				win_options = { winblend = 0 },
				mappings = {
					i = {
						["<C-u>"] = "HistoryPrev",
						["<C-e>"] = "HistoryNext",
					},
				},
			},
			select = {
				backend = "telescope",
				get_config = function(opts)
					if opts.kind == "codeaction" then
						return {
							telescope = require("telescope.themes").get_cursor {
								-- initial_mode = "normal",
								layout_config = { height = 15 },
							},
						}
					end
				end,
			},
		},
	},

	-- Fuzz finder
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			{ "nvim-lua/plenary.nvim", lazy = true },
		},
		keys = function()
			local extr_args = {
				"--hidden", -- Search hidden files that are prefixed with `.`
				"--no-ignore", -- Don’t respect .gitignore
				"-g",
				"!.git/",
				"-g",
				"!node_modules/",
				"-g",
				"!.idea/",
				"-g",
				"!pnpm-lock.yaml",
				"-g",
				"!package-lock.json",
				"-g",
				"!go.sum",
				"-g",
				"!lazy-lock.json",
				"-g",
				"!.zsh_history",
			}

			return {
				{ ",a", function() require("telescope.builtin").buffers() end },
				{ "<leader>;", function() require("telescope.builtin").command_history() end },

				-- Search
				{ "<leader>e", function() require("telescope.builtin").find_files() end },
				{
					"<leader>E",
					function()
						require("telescope.builtin").find_files {
							find_command = { "rg", "--color=never", "--smart-case", "--files", unpack(extr_args) },
						}
					end,
				},
				{ "<leader>/", function() require("telescope.builtin").live_grep() end },
				{ "<leader>?", function() require("telescope.builtin").live_grep { additional_args = extr_args } end },

				-- LSP
				{
					"<leader>l",
					function() require("telescope.builtin").lsp_references { initial_mode = "normal", reuse_win = true } end,
				},
				{
					"<leader>b",
					function() require("telescope.builtin").lsp_definitions { initial_mode = "normal", reuse_win = true } end,
				},
				{
					"<leader>m",
					function() require("telescope.builtin").lsp_type_definitions { initial_mode = "normal", reuse_win = true } end,
				},
				{
					"<leader>i",
					function() require("telescope.builtin").lsp_implementations { initial_mode = "normal", reuse_win = true } end,
				},
			}
		end,
		config = function()
			local telescope = require("telescope")
			local actions = require("telescope.actions")
			local trouble = require("trouble.sources.telescope")

			telescope.setup {
				defaults = {
					scroll_strategy = "limit",
					prompt_prefix = " ",
					selection_caret = " ",
					multi_icon = " ",
					mappings = {
						-- https://github.com/nvim-telescope/telescope.nvim/blob/master/lua/telescope/mappings.lua#L133
						i = {
							["<C-n>"] = false, -- disable default keybinding

							["<C-u>"] = actions.cycle_history_prev,
							["<C-e>"] = actions.cycle_history_next,
							["<M-u>"] = actions.preview_scrolling_up,
							["<M-e>"] = actions.preview_scrolling_down,
							["<C-h>"] = actions.select_horizontal,
							["<C-t>"] = actions.select_tab,
							["<C-q>"] = trouble.open,
						},
						n = {
							["k"] = false, -- disable default keybinding
							["<S-Tab>"] = false, -- disable default keybinding

							["<Tab>"] = actions.toggle_selection,
							["<BS>"] = actions.delete_buffer,
							["u"] = actions.move_selection_previous,
							["e"] = actions.move_selection_next,
							["U"] = function(prompt_bufnr) require("telescope.actions.set").shift_selection(prompt_bufnr, -5) end,
							["E"] = function(prompt_bufnr) require("telescope.actions.set").shift_selection(prompt_bufnr, 5) end,
							["<C-u>"] = actions.cycle_history_prev,
							["<C-e>"] = actions.cycle_history_next,
							["<M-u>"] = actions.preview_scrolling_up,
							["<M-e>"] = actions.preview_scrolling_down,
							["s"] = actions.select_vertical,
							["h"] = actions.select_horizontal,
							["t"] = actions.select_tab,
							["<C-q>"] = trouble.open,
						},
					},
					buffer_previewer_maker = function(filepath, bufnr, opts)
						local mime = vim.system({ "file", "-b", "--mime", "--", filepath }):wait().stdout or ""
						if mime:find("charset=binary", 1, true) then
							vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { "BINARY" })
						else
							require("telescope.previewers").buffer_previewer_maker(filepath, bufnr, opts)
						end
					end,
				},
				pickers = {
					find_files = { previewer = false },
					live_grep = { theme = "ivy" },

					lsp_references = { theme = "ivy" },
					lsp_definitions = { theme = "ivy" },
					lsp_type_definitions = { theme = "ivy" },
					lsp_implementations = { theme = "ivy" },
					lsp_dynamic_workspace_symbols = {
						sorter = telescope.extensions.fzy_native.native_fzy_sorter(),
					},
				},
				extensions = {
					fzy_native = {
						override_generic_sorter = true,
						override_file_sorter = true,
					},
					-- TODO: remove this once https://github.com/danielfalk/smart-open.nvim/issues/71 gets resolved
					smart_open = {
						mappings = {
							i = {
								["<C-w>"] = function() vim.api.nvim_input("<c-s-w>") end,
							},
						},
					},
				},
			}

			telescope.load_extension("fzy_native")
			telescope.load_extension("noice")
		end,
	},
	{
		"danielfalk/smart-open.nvim",
		dependencies = {
			{ "kkharji/sqlite.lua", lazy = true },
			{ "nvim-telescope/telescope-fzy-native.nvim", lazy = true },
		},
		keys = {
			{
				"<leader><leader>",
				function()
					require("telescope").extensions.smart_open.smart_open(
						require("telescope.themes").get_dropdown { cwd_only = true, previewer = false }
					)
				end,
			},
		},
		config = function() require("telescope").load_extension("smart_open") end,
	},

	-- Manage LSP servers
	{
		"mason-org/mason.nvim",
		cmd = "Mason",
		opts = {
			pip = {
				upgrade_pip = true,
			},
			ui = {
				keymaps = {
					-- https://github.com/mason-org/mason.nvim/blob/main/lua/mason/settings.lua#L87
					toggle_package_expand = "<Tab>",
					install_package = "k",
					update_all_packages = "K",
					uninstall_package = "x",
					cancel_installation = "<C-c>",
					apply_language_filter = "<C-f>",
					update_package = "<Nop>",
					check_package_version = "<Nop>",
					check_outdated_packages = "<Nop>",
				},
			},
		},
	},

	-- Find and replace
	{
		"MagicDuck/grug-far.nvim",
		config = true,
	},

	-- A pretty list to show diagnostics, references, and quickfix results
	{
		"folke/trouble.nvim",
		dependencies = {
			{ "nvim-tree/nvim-web-devicons", lazy = true },
		},
		cmd = { "Trouble" },
		keys = {
			{ ",e", ":Trouble diagnostics toggle<CR>", silent = true },
			{ ",E", ":Trouble diagnostics toggle filter.buf=0<CR>", silent = true },
			{ ",q", ":Trouble qflist toggle<CR>", silent = true },
			{
				"[q",
				function()
					if require("trouble").is_open() then
						require("trouble").prev { jump = true }
					else
						vim.cmd.cprev()
					end
				end,
			},
			{
				"]q",
				function()
					if require("trouble").is_open() then
						require("trouble").next { jump = true }
					else
						vim.cmd.cnext()
					end
				end,
			},
		},
		opts = {
			keys = {
				u = "prev",
				e = "next",

				["<Tab>"] = "jump",
				["<CR>"] = "jump_close",

				s = "jump_split",
				S = "jump_vsplit",

				za = "fold_toggle",
				zr = "fold_open",
				zc = "fold_close",
			},
		},
	},

	-- Git integration for buffers
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
				untracked = { text = "▎" },
			},
			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns
				local opts = { buf = bufnr }
				vim.keymap.set("n", "<leader>gp", gs.preview_hunk, opts)
				vim.keymap.set("n", "<leader>gb", function() gs.blame_line { full = true } end, opts)

				opts = { expr = true, buf = bufnr }
				vim.keymap.set("n", "[[", function()
					if vim.wo.diff then
						return "[["
					end
					vim.schedule(function() gs.nav_hunk("prev") end)
					return "<Ignore>"
				end, opts)

				vim.keymap.set("n", "]]", function()
					if vim.wo.diff then
						return "]]"
					end
					vim.schedule(function() gs.nav_hunk("next") end)
					return "<Ignore>"
				end, opts)
			end,
		},
	},

	-- Highlighting other uses of the word under the cursor
	{
		"RRethy/vim-illuminate",
		event = { "BufReadPost", "BufNewFile" },
		keys = { "_", "+" },
		opts = {
			delay = 200,
			filetypes_denylist = {
				"TelescopePrompt",
				"trouble",
				"neo-tree",
				"neo-tree-popup",
				"DressingInput",
				"spectre_panel",
				"Outline",
				"checkhealth",
			},
			min_count_to_highlight = 2,
		},
		config = function(_, opts)
			local illuminate = require("illuminate")
			illuminate.configure(opts)

			local function map(buffer)
				vim.keymap.set("n", "_", function() illuminate.goto_next_reference(false) end, { buf = buffer })
				vim.keymap.set("n", "+", function() illuminate.goto_prev_reference(false) end, { buf = buffer })
			end

			map(nil)
			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args) map(args.buf) end,
			})
		end,
	},

	-- Neovim plugin for Yazi
	{
		"mikavilpas/yazi.nvim",
		keys = {
			{ "<leader>y", ":Yazi<cr>", silent = true },
		},
		opts = {
			keymaps = {
				show_help = "~",
			},
		},
	},
}
