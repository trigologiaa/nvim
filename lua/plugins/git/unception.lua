local function is_headless()
	return #vim.api.nvim_list_uis() == 0
end

local function is_nested_single_file_edit()
	return #vim.api.nvim_list_uis() > 0 and vim.env.NVIM ~= nil and #vim.fn.argv() == 1
end

return {
	"samjwill/nvim-unception",
	enabled = true,
	lazy = false,
	init = function()
		if is_headless() then
			vim.g.unception_disable = true
			return
		end
		if is_nested_single_file_edit() then
			vim.g.unception_block_while_host_edits = true
		end
	end,
}
