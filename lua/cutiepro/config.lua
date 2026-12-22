local M = {}

---@class cutiepro.Config
---@field transparent boolean use the terminal background
---@field on_colors fun(colors: cutiepro.Palette) retint the palette, runs first
---@field on_highlights fun(groups: table<string, vim.api.keyset.highlight>, colors: cutiepro.Palette) runs last

---@type cutiepro.Config
M.defaults = {
	transparent = false,
	on_colors = function() end,
	on_highlights = function() end,
}

-- vim.validate takes positional arguments from 0.11 and a table before that
local function validate(name, value, expected)
	if vim.fn.has('nvim-0.11') == 1 then
		vim.validate(name, value, expected)
	else
		vim.validate({ [name] = { value, expected } })
	end
end

---Deep-merge user options into `base` and validate the result
---@param base cutiepro.Config
---@param user? table
---@return cutiepro.Config
function M.extend(base, user)
	if user ~= nil then
		validate('cutiepro options', user, 'table')
	end
	local config = vim.tbl_deep_extend('force', base, user or {})
	validate('transparent', config.transparent, 'boolean')
	validate('on_colors', config.on_colors, 'function')
	validate('on_highlights', config.on_highlights, 'function')
	return config
end

return M
