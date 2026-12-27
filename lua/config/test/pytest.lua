return {
	dap = {
		justMyCode = false,
	},
	args = {
		"--log-level",
		"DEBUG",
	},
	runner = "pytest",
	python = function(root)
		local venv = root .. "/.venv/bin/python"
		if vim.fn.executable(venv) == 1 then
			return { venv }
		end
		return { "python3" }
	end,
}
