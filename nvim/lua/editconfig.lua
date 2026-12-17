vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost", "BufFilePost" }, {
	group = vim.api.nvim_create_augroup("AutoEditorConfig", { clear = true }),
	callback = function(args)
		local buf = args.buf
		local config = vim.b[buf].editorconfig
		if type(config) ~= "table" then
			return
		end

		local opts = vim.tbl_extend("keep", config, {
			charset = "utf-8",
			end_of_line = "lf",
			indent_style = vim.api.nvim_buf_get_name(buf):match("%.ya?ml$") and "space" or "tab",
			indent_size = config.tab_width or "2",
			insert_final_newline = "true",
			max_line_length = "120",
		})
		local apply = require("editorconfig").properties
		for name, value in pairs(opts) do
			if config[name] == nil then
				apply[name](buf, value, opts)
			end
		end

		if config.trim_trailing_whitespace == nil then
			local hooks = vim.api.nvim_get_autocmds { group = "nvim.editorconfig", event = "BufWritePre", buf = buf }
			-- The one-shot final newline hook does not trim whitespace.
			if not vim.iter(hooks):any(function(hook) return not hook.once end) then
				apply.trim_trailing_whitespace(buf, "true")
			end
		end
	end,
})
