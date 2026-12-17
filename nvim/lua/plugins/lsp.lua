local M = {
	mason_tools = {
		-- Lua
		"lua-language-server", -- language server
		"stylua", -- formatter

		-- Golang
		"gopls", -- language server
		"goimports", -- formatter
		"revive", -- linter

		-- Rust (managed by `rustup`)
		-- "rustfmt", -- formatter"
		-- "rust-analyzer", -- language server

		-- Python
		"pyright", -- language server
		"ruff", -- formatter

		-- Shell
		"bash-language-server", -- language server
		"shfmt", -- formatting

		-- FE
		"typescript-language-server", -- TypeScript language server
		"css-lsp", -- CSS language server
		"json-lsp", -- JSON language server
		"tailwindcss-language-server", -- Tailwind language server
		"prettier", -- formatter
		"eslint-lsp", -- linter
		"stylelint", -- linter

		-- XML
		"html-lsp", -- HTML language server
		"tombi", -- TOML language server
		"yaml-language-server", -- YAML language server
		"lemminx", -- XML language server

		-- Docker
		"dockerfile-language-server",
		"docker-compose-language-service",

		-- GitHub Action
		"actionlint", -- linter

		-- Misc
		"cspell", -- spell checker
		"marksman", -- Markdown language server
		"sqlls", -- SQL language server
	},
	configs = {
		stylua = {
			files = { "stylua.toml", ".stylua.toml" },
			default = vim.fn.expand("$HOME/.config/rules/stylua.toml"),
		},
		revive = {
			files = { "revive.toml" },
			default = vim.fn.expand("$HOME/.config/rules/revive.toml"),
		},
		rustfmt = {
			files = { "rustfmt.toml", ".rustfmt.toml" },
			default = vim.fn.expand("$HOME/.config/rules/rustfmt.toml"),
		},
		prettier = {
			files = {
				".prettierrc",
				".prettierrc.js",
				".prettierrc.json",
				".prettierrc.yaml",
				".prettierrc.yml",
				"prettier.config.js",
			},
			default = vim.fn.expand("$HOME/.config/rules/.prettierrc.json"),
		},
		stylelint = {
			files = {
				".stylelintrc",
				".stylelintrc.js",
				".stylelintrc.json",
				".stylelintrc.yaml",
				".stylelintrc.yml",
				"stylelint.config.js",
			},
			default = vim.fn.expand("$HOME/.config/rules/stylelint/stylelint.config.js"),
		},
		eslint = {
			files = {
				"eslint.config.js",
				"eslint.config.mjs",
				"eslint.config.cjs",
			},
			default = vim.fn.expand("$HOME/.config/rules/eslint/eslint.config.js"),
		},
	},
}

function M.resolve_config(name)
	local config = M.configs[name]
	return function()
		return vim.fs.find(config.files, { path = vim.fn.getcwd(), upward = true, type = "file", follow = true })[1]
			or config.default
	end
end

function M.nix_setup()
	if vim.fn.isdirectory("/nix") == 0 then
		return
	end
	vim.lsp.config("nil_ls", {
		settings = {
			["nil"] = {
				formatting = {
					command = { "nixpkgs-fmt" },
				},
			},
		},
	})
	vim.lsp.enable("nil_ls")
end

function M.lua_setup()
	vim.lsp.config("lua_ls", {
		settings = {
			Lua = {
				completion = { postfix = "." },
				diagnostics = {
					disable = { "lowercase-global" },
					globals = { "vim" },
				},
				format = { enable = false },
				workspace = {
					checkThirdParty = false,
					ignoreDir = { ".vscode", "node_modules" },
					-- library = vim.api.nvim_get_runtime_file("", true),
				},
				runtime = { version = "LuaJIT" },
				telemetry = { enable = false },
			},
		},
	})
end

function M.fe_setup()
	vim.lsp.config("ts_ls", {
		on_attach = function(client)
			-- Use ESLint as the formatter for JS/TS files
			client.server_capabilities.documentFormattingProvider = false
			client.server_capabilities.documentRangeFormattingProvider = false
		end,
	})
	vim.lsp.config("cssls", {
		settings = {
			css = { validate = false },
		},
	})

	local eslint = vim.lsp.config.eslint
	vim.lsp.config("eslint", {
		filetypes = {
			"json",
			"jsonc",
			"json5",
			"yaml",
			"yaml.docker-compose",
			"toml",
			unpack(eslint.filetypes),
		},
		settings = {
			packageManager = "pnpm",
			nodePath = vim.fn.expand("$PNPM_HOME/global/5/node_modules"),
		},
		on_attach = function(client, buf)
			eslint.on_attach(client, buf)
			client.server_capabilities.documentFormattingProvider = true
			client.server_capabilities.documentRangeFormattingProvider = true
		end,
	})
	-- Keep fallback rules on a separate client, even when both roots are the same.
	vim.lsp.config(
		"eslint_fallback",
		vim.tbl_deep_extend("force", vim.lsp.config.eslint, {
			root_dir = function(buf, on_dir)
				local root
				eslint.root_dir(buf, function(dir) root = dir end)
				if not root then
					on_dir(vim.fn.getcwd())
				end
			end,
			settings = { options = { overrideConfigFile = M.configs.eslint.default } },
		})
	)
end

function M.python_setup()
	-- Disable hints, which are covered by `ruff`
	-- https://github.com/lkhphuc/dotfiles/blob/6de9bd6fd5526c337445dc40000ec1573d4e351e/nvim/lua/plugins/extras/python.lua#L9
	local capabilities = {
		textDocument = {
			publishDiagnostics = {
				tagSupport = { valueSet = { 2 } },
			},
		},
	}

	vim.lsp.config("pyright", {
		capabilities = capabilities,
		settings = {
			python = {
				analysis = {
					diagnosticSeverityOverrides = {
						-- https://microsoft.github.io/pyright/#/configuration?id=diagnostic-rule-defaults
						reportMissingImports = "error",
						reportUndefinedVariable = "none",
					},
					typeCheckingMode = "off",
				},
			},
		},
	})
end

function M.json_setup()
	vim.lsp.config("jsonls", {
		settings = {
			json = {
				schemas = require("schemastore").json.schemas(),
				validate = { enable = true },
			},
		},
	})
end

function M.yaml_setup()
	vim.lsp.config("yamlls", {
		settings = {
			yaml = {
				schemas = require("schemastore").yaml.schemas(),
			},
		},
	})
end

return {
	-- Configurations for build-in LSP of nvim
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"saghen/blink.cmp",
			{
				"WhoIsSethDaniel/mason-tool-installer.nvim",
				opts = { ensure_installed = M.mason_tools },
			},
			{ "b0o/SchemaStore.nvim", lazy = true },
		},
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			M.nix_setup()
			M.lua_setup()
			M.fe_setup()
			M.python_setup()
			M.json_setup()
			M.yaml_setup()

			vim.lsp.enable {
				"lua_ls",
				"gopls",
				"ts_ls",
				"html",
				"cssls",
				"eslint",
				"eslint_fallback",
				"tailwindcss",
				"pyright",
				"jsonls",
				"yamlls",
				"marksman",
			}

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
				callback = function(event)
					vim.keymap.set({ "n", "v" }, "<C-CR>", vim.lsp.buf.code_action, { buf = event.buf })

					-- Jump to next/previous diagnostic
					vim.keymap.set(
						"n",
						"[e",
						function() vim.diagnostic.jump { count = -1, severity = vim.diagnostic.severity.ERROR } end,
						{ buf = event.buf }
					)
					vim.keymap.set(
						"n",
						"]e",
						function() vim.diagnostic.jump { count = 1, severity = vim.diagnostic.severity.ERROR } end,
						{ buf = event.buf }
					)
				end,
			})
		end,
	},

	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		config = function()
			local conform = require("conform")
			local stylua_config = M.resolve_config("stylua")
			local rustfmt_config = M.resolve_config("rustfmt")
			local prettier_config = M.resolve_config("prettier")
			local stylelint_config = M.resolve_config("stylelint")

			conform.formatters.stylua = {
				prepend_args = function() return { "--config-path", stylua_config(), "--no-editorconfig" } end,
			}
			conform.formatters.rustfmt = {
				prepend_args = function() return { "--config-path", rustfmt_config() } end,
			}
			conform.formatters.prettier = {
				prepend_args = function() return { "--config", prettier_config() } end,
			}
			conform.formatters.stylelint = {
				prepend_args = function() return { "-c", stylelint_config() } end,
			}

			conform.setup {
				formatters_by_ft = {
					-- Lua
					lua = { "stylua" },
					luau = { "stylua" },

					-- Golang
					go = { "goimports" },

					-- Rust
					rust = { "rustfmt" },

					-- Python
					python = { "ruff_format" },

					-- JavaScript
					-- javascript = { "prettier" },
					-- javascriptreact = { "prettier" },
					-- ["javascript.jsx"] = { "prettier" },
					-- typescript = { "prettier" },
					-- typescriptreact = { "prettier" },
					-- ["typescript.jsx"] = { "prettier" },

					-- JSON/XML
					json = { "prettier" },
					jsonc = { "prettier" },
					json5 = { "prettier" },
					yaml = { "prettier" },
					["yaml.docker-compose"] = { "prettier" },
					html = { "prettier" },

					-- Markdown
					markdown = { "prettier" },
					["markdown.mdx"] = { "prettier" },

					-- CSS
					css = { "prettier", "stylelint" },
					less = { "prettier", "stylelint" },
					scss = { "prettier", "stylelint" },
					sass = { "prettier", "stylelint" },
				},
				format_after_save = {
					lsp_format = "fallback",
				},
				notify_on_error = false,
			}
		end,
	},

	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				go = { "revive" },
				css = { "stylelint" },
				less = { "stylelint" },
				scss = { "stylelint" },
				sass = { "stylelint" },
			}

			local revive, stylelint = lint.linters.revive, lint.linters.stylelint
			revive.args = vim.list_extend({ "-config", M.resolve_config("revive") }, revive.args)
			stylelint.args = vim.list_extend({ "-c", M.resolve_config("stylelint") }, stylelint.args)

			vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
				group = vim.api.nvim_create_augroup("Linting", { clear = true }),
				callback = function(args)
					lint.try_lint()
					if vim.api.nvim_buf_get_name(args.buf):match("/%.github/workflows/[^/]+%.ya?ml$") then
						lint.try_lint("actionlint")
					end
				end,
			})
		end,
	},

	-- Integrating non-LSPs like Prettier
	{
		"nvimtools/none-ls.nvim",
		dependencies = {
			{ "nvim-lua/plenary.nvim", lazy = true },
			{
				"WhoIsSethDaniel/mason-tool-installer.nvim",
				opts = { ensure_installed = M.mason_tools },
			},
			{ "davidmh/cspell.nvim", lazy = true },
		},
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local nls = require("null-ls")
			local cspell = require("cspell")

			nls.setup {
				sources = {
					cspell.diagnostics.with {
						diagnostics_postprocess = function(diagnostic) diagnostic.severity = vim.diagnostic.severity.HINT end,
					},
					cspell.code_actions,

					nls.builtins.code_actions.gitrebase,
				},
			}
		end,
	},
}
